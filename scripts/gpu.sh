#!/usr/bin/env bash
# Sourced by lab. Run in the bundle directory, with k and waitfor from lab.
kwok_version=v0.8.0
fake='labs.kueue.dev/managed-by=kueue-labs'
baseline(){
  k get nodes -o json | jq -ce '
    [.items[] | select(.metadata.annotations["kwok.x-k8s.io/node"]!="fake") |
    {name:.metadata.name,uid:.metadata.uid,host:.metadata.labels["kubernetes.io/hostname"],
     worker:(.metadata.labels|has("node-role.kubernetes.io/control-plane")|not),
     capacity:.status.capacity,ready:any(.status.conditions[]?;.type=="Ready" and .status=="True")}]
    |sort_by(.name)|select(length==2 and all(.[];.ready) and ([.[]|select(.worker)]|length)==1)'
}
real_nodes(){
  local actual
  actual=$(baseline) || return 1
  [[ -s real.json && $actual == "$(cat real.json)" ]]
}
worker_host(){ jq -er '.[]|select(.worker)|.host' real.json; }
# Scope both controllers to the original worker, even on repeated installs.
pin(){
  local host
  host=$(worker_host)
  [[ $host =~ ^[a-z0-9.-]+$ ]]
  sed "/^kind: Deployment$/,/^---$/ { /^    spec:$/a\\      nodeSelector: {kubernetes.io/hostname: $host}
}" "$1" > "$2"
  grep -Fq "nodeSelector: {kubernetes.io/hostname: $host}" "$2"
}
asset(){
  local file=$1 digest=$2
  if [[ ! -s $file ]]; then
    curl -fsSL --max-time 45 --retry 2 --retry-all-errors "https://github.com/kubernetes-sigs/kwok/releases/download/$kwok_version/$file" -o "$file.$$"
    echo "$digest  $file.$$" | sha256sum -c -
    mv "$file.$$" "$file"
  fi
  echo "$digest  $file" | sha256sum -c -
}
prepare_kwok(){
  asset kwok.yaml a4c16e6431e382dcb5c1903139344b7a68652f16a6460337fe17a678a426f405
  asset stage-fast.yaml 2f28d95564ec43056c0873f7a25ac7d2a5bba4c8496c72f8b3ee73fd4f54ee24
  pin kwok.yaml controller.yaml
  # A fake InternalIP can make the real CNI program routes via the KWOK Pod.
  # Both node stages need only a hostname. Keep Pod scheduling independent of IPs.
  awk '
    /^      addresses:$/ || /hasInternalIP := false/ { skip=1 }
    skip && /^      {{ with NodePort }}/ {
      print "      addresses:"
      print "      - address: {{ .metadata.name | Quote }}"
      print "        type: Hostname"
      skip=0
    }
    !skip
  ' stage-fast.yaml | sed '
    /^  name: pod-complete$/,/^---$/ { /^  selector:$/a\    matchLabels:\n      labs.kueue.dev/simulation: gpu-job\n      labs.kueue.dev/action: complete
}' > stages.yaml
  grep -q 'labs.kueue.dev/action: complete' stages.yaml
}
kwok_ready(){
  local config
  config=$(k -n kube-system get cm kwok -o jsonpath='{.data.kwok\.yaml}') || return 1
  grep -Fxq '  manageAllNodes: false' <<<"$config" &&
  grep -Fxq "  manageNodesWithAnnotationSelector: 'kwok.x-k8s.io/node=fake'" <<<"$config" &&
  k -n kube-system get deployment kwok-controller -o json | jq -e --arg host "$(worker_host)" --arg v "$kwok_version" '
    .spec.template.spec.nodeSelector["kubernetes.io/hostname"]==$host and
    .spec.template.spec.containers[0].image==("registry.k8s.io/kwok/kwok:"+$v) and
    .status.observedGeneration==.metadata.generation and .status.availableReplicas==1' >/dev/null
}
stages_ready(){
  k get stages.kwok.x-k8s.io -o json | jq -e '
    (.items|map(.metadata.name)) as $names |
    (["node-heartbeat-with-lease","node-initialize","pod-ready","pod-delete","pod-complete"]-$names|length)==0 and
    any(.items[];.metadata.name=="pod-complete" and
      .spec.selector.matchLabels["labs.kueue.dev/action"]=="complete" and
      .spec.selector.matchLabels["labs.kueue.dev/simulation"]=="gpu-job")' >/dev/null
}
gpu_ready(){
  # Validate the full topology and both capacity fields.
  k get nodes -l "$fake" -o json | jq -e '
    .items | length==8 and all(.[];
      .metadata.name as $name | .metadata.labels as $l |
      ([$name|capture("^gpu-(?<m>a100|h100)-0(?<i>[1-4])$")][0]) as $id |
      $id!=null and (
      ($id.i|tonumber>2) as $second |
      .metadata.annotations["kwok.x-k8s.io/node"]=="fake" and
      all(.status.addresses[]?;.type!="InternalIP") and
      $l["kubernetes.io/hostname"]==$name and $l["labs.kueue.dev/node-type"]=="virtual-gpu" and
      $l["nvidia.com/gpu.product"]==("NVIDIA-"+($id.m|ascii_upcase)) and
      $l["topology.kubernetes.io/zone"]==(if $second then "zone-b" else "zone-a" end) and
      $l["labs.kueue.dev/rack"]==("rack-0"+((if $second then 2 else 0 end)+(if $id.m=="a100" then 1 else 2 end)|tostring)) and
      any(.spec.taints[]?;.key=="kwok.x-k8s.io/node" and .value=="fake" and .effect=="NoSchedule") and
      any(.status.conditions[]?;.type=="Ready" and .status=="True") and
      all((.status.capacity,.status.allocatable); .["nvidia.com/gpu"]=="8" and .cpu=="128" and .memory=="1Ti")))' >/dev/null
}
guard_nodes(){
  real_nodes
  k get nodes -o json | jq -e 'all(.items[];
    if (.metadata.name|startswith("gpu-")) or .metadata.annotations["kwok.x-k8s.io/node"]=="fake"
    then .metadata.labels["labs.kueue.dev/managed-by"]=="kueue-labs" and .metadata.annotations["kwok.x-k8s.io/node"]=="fake"
    else true end)' >/dev/null
}
install_stages(){
  local desired live missing
  desired=$(k create --dry-run=client -f stages.yaml -o json | jq -sce '
    [ .[] | if .kind=="List" then .items[] else . end ] | select(length==5)')
  live=$(k get stages.kwok.x-k8s.io -o json)
  missing=$(jq -ce --argjson desired "$desired" '
    def normalized: .weight //= 0 | .next.statusSubresource //= "status";
    (.items | INDEX(.metadata.name)) as $current |
    [$desired[] as $d | $d.metadata.name as $name |
       if $current[$name]==null then $d
       elif ($current[$name].spec | normalized)!=($d.spec | normalized)
       then error("[CONFLICT] Stage "+$name+" differs. Inspect with lab inspect stages")
       else empty end]' <<<"$live")
  if [[ $missing == '[]' ]]; then echo 'Reusing KWOK Stages'
  else jq '{apiVersion:"v1",kind:"List",items:.}' <<<"$missing" | k create -f -; fi
}
setup_gpu(){
  local mode=$1
  guard_nodes
  if [[ $mode == all || $mode == kwok ]]; then
    prepare_kwok
    local image
    image=$(k -n kube-system get deploy kwok-controller --ignore-not-found -o jsonpath='{.spec.template.spec.containers[0].image}')
    if [[ -n $image && $image != "registry.k8s.io/kwok/kwok:$kwok_version" ]]; then
      echo "[CONFLICT] Expected KWOK $kwok_version, found $image"; return 1
    fi
    if [[ -z $image ]]; then k apply --server-side -f controller.yaml
    else echo "Reusing KWOK $kwok_version"; fi
    waitfor 120 kwok_ready
    if [[ $mode == kwok ]]; then return; fi
  fi
  if [[ $mode == all || $mode == stages ]]; then
    kwok_ready
    if [[ $mode == stages ]]; then prepare_kwok; fi
    install_stages
    waitfor 30 stages_ready
    if [[ $mode == stages ]]; then return; fi
  fi
  kwok_ready
  stages_ready
  if gpu_ready; then echo 'Reusing virtual nodes'; return 0; fi
  local file name
  for file in nodes/*.yaml; do
    name=$(k get -f "$file" --ignore-not-found -o name)
    if [[ -z $name ]]; then k create -f "$file"; fi
  done
  waitfor 60 gpu_ready
}
gpu_table(){
  local pods
  pods=$(k get pods -A -o json | jq -c '
    [.items[] | select(.spec.nodeName and .status.phase!="Succeeded" and .status.phase!="Failed") |
    {node:.spec.nodeName,n:([.spec.containers[].resources.requests["nvidia.com/gpu"]//"0"|tonumber]|add)}]')
  k get nodes -l "$fake" -o json | jq -r --argjson pods "$pods" '
    [.items[]|.metadata.name as $name|(.status.allocatable["nvidia.com/gpu"]|tonumber) as $n|
      ([$pods[]|select(.node==$name)|.n]|add//0) as $used |
      [$name,.metadata.labels["nvidia.com/gpu.product"],$n,$used,$n-$used]] as $rows|
    (["NODE","MODEL","TOTAL","REQUESTED","FREE"],$rows[],["TOTAL","-",($rows|map(.[2])|add//0),($rows|map(.[3])|add//0),($rows|map(.[4])|add//0)])|@tsv'
}
complete(){
  [[ $# == 4 && $1 == complete && $3 == -n && $4 =~ ^tenant-[ab]$ && $2 =~ ^[a-z0-9-]+$ ]]
  local uid rows pod node rv job_data
  job_data=$(k -n "$4" get job "$2" -o json)
  uid=$(jq -er 'select(.spec.template.metadata.labels["labs.kueue.dev/simulation"]=="gpu-job")|.metadata.uid' <<<"$job_data")
  if [[ -s "$4-$2.uid" && $(cat "$4-$2.uid") != "$uid" ]]; then
    echo "[FAIL] Job was replaced" >&2
    return 1
  fi
  if jq -e 'any(.status.conditions[]?; .type=="Complete" and .status=="True")' <<<"$job_data" >/dev/null; then
    echo "[ OK ] Already complete: $2"
    return 0
  fi
  rows=$(k -n "$4" get pods -l "batch.kubernetes.io/controller-uid=$uid" -o json | jq -er --arg uid "$uid" '
    [.items[]|select(.status.phase=="Running" and .metadata.deletionTimestamp==null and
      any(.metadata.ownerReferences[]?;.controller and .kind=="Job" and .uid==$uid) and
      .metadata.labels["labs.kueue.dev/simulation"]=="gpu-job" and .metadata.labels["labs.kueue.dev/action"]=="hold") |
      [.metadata.name,.spec.nodeName,.metadata.resourceVersion]|@tsv] | select(length>0)[]')
  while read -r pod node rv; do
    k get node "$node" -o json | jq -e '.metadata.annotations["kwok.x-k8s.io/node"]=="fake" and .metadata.labels["labs.kueue.dev/managed-by"]=="kueue-labs"' >/dev/null
    k -n "$4" label pod "$pod" --resource-version="$rv" labs.kueue.dev/action=complete --overwrite
  done <<<"$rows"
}
