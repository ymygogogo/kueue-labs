#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "$(readlink -f "$0")")"
version=$(cat version)
log=/var/log/kueue-labs/install.log
url=https://github.com/kubernetes-sigs/kueue/releases/download/$version/manifests.yaml
sys=kueue-system
deploy=kueue-controller-manager
k(){ kubectl --request-timeout=6s "$@"; }
waitfor(){
  local stop=$((SECONDS+$1))
  shift
  until "$@"; do
    if ((SECONDS>=stop)); then echo "[FAIL] Timeout $*" >&2; return 1; fi
    echo "[INFO] Waiting for $* ($SECONDS s)" >&2
    sleep 2
  done
}
source ./gpu.sh
source ./observe.sh
: "${kwok_version:?}"
nodes(){ real_nodes; }
verify(){
  local hash
  if [[ -s sha256 ]]; then hash=$(cat sha256)
  else
    hash=$(curl -fsSL --max-time 30 "https://api.github.com/repos/kubernetes-sigs/kueue/releases/tags/$version" |
      jq -er '.assets[]|select(.name=="manifests.yaml")|.digest|capture("^sha256:(?<hex>[0-9a-f]{64})$").hex') || return 1
  fi
  [[ $hash =~ ^[0-9a-f]{64}$ ]] && echo "$hash  $1" | sha256sum -c -
}
fetch(){
  if [[ ! -s manifests.yaml ]]; then
    curl -fsSL --retry 2 --retry-all-errors --max-time 30 "$url" -o "download.$$"
    verify "download.$$"
    mv "download.$$" manifests.yaml
  else verify manifests.yaml; fi
}
controller(){
  k -n "$sys" get deployment "$deploy" -o json | jq -e --arg v "$version" --arg host "$(worker_host)" '
    .spec.template.spec.nodeSelector["kubernetes.io/hostname"]==$host and
    any(.spec.template.spec.containers[]; .image|contains(":"+$v) and (split("@")[0]|endswith(":"+$v))) and
    .status.observedGeneration==.metadata.generation and .status.availableReplicas>=1' >/dev/null
}
webhook(){
  k -n "$sys" get endpointslices -o json | jq -e 'any(.items[];(.metadata.labels["kubernetes.io/service-name"]|contains("webhook")) and any(.endpoints[]?;.conditions.ready==true))' >/dev/null &&
  sed '/namespace: tenant-a/d;s/suspend: true/suspend: false/;s/name: train-a-01$/name: kueue-lab-dry-run/' resources/train-a-01.yaml |
    k create --dry-run=server -n default -f - -o json | jq -e '.spec.suspend==true' >/dev/null
}
core(){
  local crd
  controller || return 1
  for crd in resourceflavors clusterqueues localqueues workloads; do
    k get crd "$crd.kueue.x-k8s.io" -o json | jq -e '
    any(.spec.versions[];.name=="v1beta2" and .served) and any(.status.conditions[];.type=="Established" and .status=="True")' >/dev/null || return 1
  done
  webhook
}
# Emit one redacted record per manifest object, including missing objects.
records(){
  local source=$1 path=$2 mode=$3
  local -a args=(create --dry-run=client --validate=false)
  if [[ $mode == live ]]; then args=(get --ignore-not-found); fi
  k "${args[@]}" -f "$path" -o json | jq -cs --arg source "$source" '
    [.[] | (if .kind=="List" then .items[] else . end) |
    {source:$source,kind,name:.metadata.name,ns:(.metadata.namespace//"-"),
    state:([.status.conditions[]? | select(.type=="Available" or .type=="Active" or .type=="Established") | .type+"="+.status][0]//.status.phase//"Present")}]'
}
deps(){ jq -r '.deps[]' course.json; }
report(){
  local path source expected actual result='[]'
  for path in controller.yaml stages.yaml nodes/ manifests.yaml $(deps); do
    case $path in
      manifests.yaml) source=KUEUE;;
      controller.yaml|stages.yaml|nodes/) source=KWOK;;
      *) source=PREREQUISITE; path=resources/$path.yaml;;
    esac
    # Before the CRDs exist kubectl cannot even map a client-side dry run.
    if [[ $path == stages.yaml && -z $(k get crd stages.kwok.x-k8s.io --ignore-not-found -o name) ]]; then
      expected=$(awk '/^kind: Stage$/{stage=1} stage && /^  name: /{print $2;stage=0}' stages.yaml |
        jq -Rsc 'split("\n")|map(select(length>0)|{source:"KWOK",kind:"Stage",name:.,ns:"-"})')
      actual='[]'
    elif [[ -f $path.json ]] && jq -e '.apiVersion|startswith("kueue.x-k8s.io/")' "$path.json" >/dev/null &&
       [[ -z $(k get crd "$(jq -r '.kind|ascii_downcase' "$path.json")s.kueue.x-k8s.io" --ignore-not-found -o name) ]]; then
      expected=$(jq -c '[{source:"PREREQUISITE",kind,name:.metadata.name,ns:(.metadata.namespace//"-")}]' "$path.json")
      actual='[]'
    else
      expected=$(records "$source" "$path" desired)
      actual=$(records "$source" "$path" live)
    fi
    result=$(jq -cn --argjson r "$result" --argjson e "$expected" --argjson a "$actual" '
      def key:[.kind,.ns,.name];
      $r+[$e[] as $x|([$a[]|select(key==($x|key))][0]//($x+{state:"Missing"}))]')
  done
  if [[ ${1:-} != --plan ]]; then
    local n live found
    for n in tenant-a tenant-b; do
      found=$(k get ns "$n" --ignore-not-found -o name); if [[ -z $found ]]; then continue; fi
      live=$(k -n "$n" get jobs,workloads.kueue.x-k8s.io,pods -o json |
        jq -c '[.items[]|{kind,name:.metadata.name,ns:.metadata.namespace,
          source:(if any(.metadata.ownerReferences[]?;.controller==true) then "CONTROLLER"
            elif .kind=="Job" and .metadata.labels["kueue.x-k8s.io/queue-name"]=="default" then "EXERCISE" else "UNKNOWN" end),
          state:(.status.phase//([.status.conditions[]?|select(.status=="True")|.type]|join(","))|if .=="" then "Present" else . end)}]')
      result=$(jq -cn --argjson r "$result" --argjson a "$live" '$r+$a')
    done
  fi
  case ${1:-} in
    --json) echo "$result";;
    *) echo 'Source  Kind  Namespace  Name  Status'
       jq -r --arg filter "${1:-}" '.[]|select(
       if $filter=="--system" then .source=="KUEUE" or .source=="KWOK" elif $filter=="--lab" then .source=="PREREQUISITE" or .source=="EXERCISE" or .source=="CONTROLLER"
       elif $filter=="--crds" then .kind=="CustomResourceDefinition" else true end)
       |[.source,.kind,.ns,.name,.state]|@tsv' <<<"$result";;
  esac
}
compatible(){
  local images
  images=$(k get deploy "$deploy" -n "$sys" --ignore-not-found -o jsonpath='{.spec.template.spec.containers[*].image}')
  if [[ -n $images && ${images%%@*} != "registry.k8s.io/kueue/kueue:$version" ]]; then
    echo "Version conflict $images"; return 1
  fi
}
prerequisite(){
  local path="resources/$1.yaml" actual
  jq -e --arg name "$1" '.deps|index($name)!=null' course.json >/dev/null
  actual=$(k get -f "$path" --ignore-not-found -o json)
  if [[ -z $actual ]]; then
    k create -f "$path"
  elif jq -e --slurpfile wanted "$path.json" '
    $wanted[0] as $w |
    if .kind=="Namespace" then .metadata.labels["labs.kueue.dev/tenant"]==$w.metadata.labels["labs.kueue.dev/tenant"]
    elif .kind=="ResourceFlavor" then .spec.nodeLabels==$w.spec.nodeLabels and .spec.nodeTaints==$w.spec.nodeTaints
    elif .kind=="ClusterQueue" then .spec.resourceGroups==$w.spec.resourceGroups and
       .spec.namespaceSelector==$w.spec.namespaceSelector and (.spec.cohortName//"")=="" and (.spec.stopPolicy//"None")=="None"
    else .spec.clusterQueue==$w.spec.clusterQueue and (.spec.stopPolicy//"None")=="None" end' <<<"$actual" >/dev/null; then
    echo "Reusing $1"
  else
    echo "[CONFLICT] $path. No changes made to this object."
    jq -c '{expected:(.spec//.metadata.labels)}' "$path.json"
    jq -c '{actual:(.spec//.metadata.labels)}' <<<"$actual"
    echo "Inspect: kubectl get -f /opt/kueue-labs/$path -o yaml"
    return 1
  fi
}
install(){
  exec 9>install.lock
  flock -n 9 || { echo 'Installation in progress'; exit 1; }
  exec > >(tee -a "$log") 2>&1
  echo "$1" > last
  trap 'echo "Failed. Inspect $log then run lab retry"' ERR
  echo "Checking both nodes and target $version"
  nodes
  compatible
  case $1 in
    all) setup_gpu all;;
    kwok|stages|nodes) setup_gpu "$1"; return;;
    *) kwok_ready; stages_ready; gpu_ready;;
  esac
  echo "Verifying manifest $url"
  fetch
  pin manifests.yaml kueue.yaml
  local x
  compatible
  if [[ $1 != deps ]]; then
    if core 2>/dev/null && report --json | jq -e 'all(.[]|select(.source=="KUEUE");.state!="Missing")' >/dev/null; then echo 'Reusing Kueue'
    else
      echo 'kubectl apply --server-side -f kueue.yaml'
      k apply --server-side -f kueue.yaml
    fi
  fi
  echo "[INFO] Waiting for controller and webhook"
  waitfor 300 controller
  waitfor 120 core
  if [[ $1 != kueue ]]; then
    for x in $(deps); do
      prerequisite "$x"
    done
    echo 'Checking chapter resources and queues'
    waitfor 60 ./check environment
  fi
  report
  echo "Done ($SECONDS s) log $log"
}
case ${1:-help} in
  explain)
    jq -er --arg name "${2:-}" '
      .[$name] // error("Choose one of "+(keys|join(", "))) |
      .en, "", ("Access  "+.access), "Try", .example' tools.json;;
  preflight)
    if [[ ! -s real.json ]]; then
      waitfor 180 baseline
      baseline > real.json
    fi
    waitfor 180 nodes
    k version -o json | jq -e '.serverVersion | .gitVersion, ((.minor|capture("^(?<n>[0-9]+)").n|tonumber)>=35)'
    k get nodes -o wide
    if [[ ! -s before ]]; then
      k get ns,deploy,crd -A -o name > "before.$$"
      mv "before.$$" before
    fi;;
  plan)
    echo "Platform: two real nodes. KWOK $kwok_version controller, five Stages, four A100 and four H100 nodes (64 simulated GPUs). No containers run on virtual nodes."
    echo "Tools in /opt/kueue-labs"
    k get nodes
    echo "Target Kueue $version · CRDs, RBAC, controller, webhook"
    k get deploy -n "$sys"
    jq -r '.en.plan' course.json
    echo 'Run lab install or follow manual steps. Details: lab plan --full'
    if [[ ${2:-} == --full ]]; then prepare_kwok; fetch; report --plan; fi;;
  compatible) compatible;;
  prerequisite) prerequisite "${2:?resource}";;
  prepare) guard_nodes; prepare_kwok;;
  prepare-kueue) verify manifests.yaml; pin manifests.yaml kueue.yaml;;
  nodes) k get nodes -L nvidia.com/gpu.product,topology.kubernetes.io/zone,labs.kueue.dev/rack;;
  gpu) gpu_table | table_view;;
  quota) quota_table | table_view;;
  jobs|workloads) job_table "$1" | table_view;;
  trace) [[ $# == 4 && $3 == -n ]] || { echo 'Usage: lab trace JOB -n NAMESPACE'; exit 2; }
         job_table trace "$2" "$4"; quota_table | table_view;;
  summary) summary;;
  queues) k get clusterqueues,localqueues -A;;
  capture)
    [[ $# == 2 && $2 =~ ^(expanded|released|invalid|blocked|resumed)$ ]] || exit 2
    tmp=$(mktemp .capture.XXXXXX)
    trap 'rm -f "$tmp"' EXIT
    # Each retry gets a clean file. Never preserve output from a failed assertion.
    snapshot(){ ./check "$1" > "$tmp"; }
    waitfor 60 snapshot "$2"
    jq -e --arg phase "$2" '.phase==$phase' "$tmp" >/dev/null
    if [[ -e .$2.json ]]; then cmp "$tmp" ".$2.json"
    else mv "$tmp" ".$2.json"; fi
    echo "[ OK ] Recorded $2";;
  remember)
    [[ $# == 4 && $3 == -n && $4 =~ ^tenant-[ab]$ && $2 =~ ^[a-z0-9-]+$ ]]
    uid=$(k -n "$4" get job "$2" -o json | jq -er .metadata.uid)
    if [[ -s "$4-$2.uid" ]]; then [[ $(cat "$4-$2.uid") == "$uid" ]] || { echo "[FAIL] Job was replaced"; exit 1; }
    else echo "$uid" > "$4-$2.uid"; fi;;
  job) shift; complete "$@";;
  fetch) fetch;;
  verify-manifest) path=${2:?file}; [[ $path == /* ]] || path=$OLDPWD/$path; verify "$path";;
  manifest) [[ ${2:-} == list ]]; path=${3:-manifests.yaml}; [[ $path == /* ]] || path=$OLDPWD/$path
    records KUEUE "$path" desired | jq -r '.[]|[.kind,.ns,.name]|@tsv';;
  install) case ${2:-all} in all|deps|kueue|kwok|stages|nodes) install "${2:-all}";; *) exit 2;; esac;;
  retry) install "$(cat last)";;
  logs) tail -100 "$log";;
  inventory) prepare_kwok >&2; fetch >&2; report "${2:-}";;
  version) echo "Target $version"; k version; k get deploy "$deploy" -n "$sys" -o jsonpath='{.spec.template.spec.containers[*].image}{"\n"}';;
  status) gpu_table | table_view; k get nodes; kwok_ready; stages_ready; gpu_ready; k get pods -n "$sys"; k get clusterqueues,localqueues -A; k get clusterqueues -o json | jq -c '.items[]|{name:.metadata.name,resources:.spec.resourceGroups,reserved:.status.flavorsReservation,admitted:.status.flavorsUsage}'; core;;
  inspect)
    case ${2:-} in
      kwok) k -n kube-system get deployment kwok-controller -o wide; k -n kube-system get cm kwok -o yaml;;
      stages) k get stages.kwok.x-k8s.io -o yaml;;
      controller) k describe deploy "$deploy" -n "$sys";;
      webhook) k get svc,endpointslices -n "$sys"; k get mutatingwebhookconfigurations,validatingwebhookconfigurations;;
      crds) k api-resources --api-group=kueue.x-k8s.io;;
      config) k get configmaps -n "$sys" -o yaml;;
      queues) k get clusterqueues,localqueues,workloads -A -o yaml;;
      *) exit 2;;
    esac;;
  check)
    case ${2:-} in
      webhook) webhook;;
      base) real_nodes;;
      kwok) waitfor 150 kwok_ready;;
      stages) waitfor 45 stages_ready;;
      nodes) waitfor 90 gpu_ready;;
      core) core;;
      *) if waitfor 45 ./check "${2:?step}"; then echo "[ OK ] Check passed"
         else
           jq -r --arg s "$2" 'if $s=="environment" then .en.plan else .en.expected[($s|tonumber)-1] end | "Expected: "+.' course.json
           echo "Actual state (inspect with lab summary)"
           if ! summary; then echo "Check lab inventory and lab logs"; fi
           "$0" hint "$2"; exit 1; fi;;
    esac;;
  hint) jq -r --arg s "${2:-environment}" '.en.hints[$s]//.en.plan' course.json;;
  *) echo 'Installation and diagnostics'
     echo 'lab explain quota|gpu|nodes|queues|jobs|workloads|trace|summary|capture|remember|complete|check'
     echo 'lab capture expanded|released|invalid|blocked|resumed (use only at the indicated transition)'
     echo 'lab nodes | gpu | jobs | workloads | quota | summary | trace JOB -n NAMESPACE | queues | job complete NAME -n NAMESPACE | inspect kwok|stages'
     echo 'lab plan [--full] | install [kwok|stages|nodes|kueue|deps] | retry | logs | inventory [--system|--lab|--crds|--json] | status | version | inspect controller|webhook|crds|config|queues | check environment|N | hint N';;
esac
