#!/usr/bin/env bash
set -euo pipefail
k(){ kubectl --request-timeout=4s "$@"; }
get(){ k get "$@" -o json; }
testjson(){ jq -e "$1" >/dev/null; }
ns(){ get ns "tenant-$1" | jq -e --arg n "tenant-$1" '.metadata.labels["labs.kueue.dev/tenant"]==$n' >/dev/null; }
active='any(.status.conditions[]?;.type=="Active" and .status=="True")'
source ./gpu.sh
source ./observe.sh
flavor(){
  get resourceflavor "gpu-$1" | jq -e --arg model "NVIDIA-${1^^}" '
    .spec.nodeLabels["nvidia.com/gpu.product"]==$model and
    .spec.nodeLabels["labs.kueue.dev/node-type"]=="virtual-gpu" and
    any(.spec.nodeTaints[]?;.key=="kwok.x-k8s.io/node" and .value=="fake" and .effect=="NoSchedule")' >/dev/null
}
cq(){
  local data
  data=$(get clusterqueue "tenant-$1-cq")
  testjson "$active" <<<"$data"
  jq -e --arg tenant "tenant-$1" --arg q "$2" --arg models "$3" '
    (.spec.cohortName//"")=="" and .spec.namespaceSelector.matchLabels["labs.kueue.dev/tenant"]==$tenant and
    (.spec.resourceGroups|length==1) and
    (.spec.resourceGroups[0].coveredResources|sort)==["cpu","memory","nvidia.com/gpu"] and
    (.spec.resourceGroups[0].flavors |
      (map(.name)==($models|split(",")|map("gpu-"+.))) and
      all(.[]; (.resources|map({key:.name,value:.nominalQuota})|from_entries)==
        {"cpu":"128","memory":"1Ti","nvidia.com/gpu":$q}))' <<<"$data" >/dev/null
}
lq(){
  get localqueue default -n "tenant-$1" | testjson "$active and .spec.clusterQueue==\"tenant-$1-cq\""
}
# Compare both status ledgers independently. Never infer zero from a missing row.
ledger(){
  jq -e --argjson expected "$1" '
    .status | [.flavorsUsage,.flavorsReservation] | all(.[];
      [.[]? as $f | $f.resources[]? | select(.name=="nvidia.com/gpu") |
        {key:$f.name,value:(.total|tonumber)}] |
      length==($expected|length) and from_entries==$expected)' >/dev/null
}
usage(){
  local tenant=tenant-${2:-a} expected
  expected=$(jq -cn --arg model "gpu-${3:-a100}" --argjson n "$1" '{($model):$n}')
  get clusterqueue "$tenant-cq" | ledger "$expected"
  if [[ $(jq -r .id course.json) == 04 ]]; then
    get localqueue default -n "$tenant" | ledger "$expected"
  fi
}
dual(){
  get clusterqueue tenant-a-cq | ledger "{\"gpu-a100\":$1,\"gpu-h100\":$2}"
}
unschedulable(){
  testjson '.status.phase=="Pending" and .spec.nodeName==null and
    any(.status.conditions[]?;.type=="PodScheduled" and .status=="False" and
      .reason=="Unschedulable" and (.message|contains("Insufficient nvidia.com/gpu")))'
}
job(){
  local n=tenant-$1 name=$2 state=$3 count=$4 model=${5:-a100} j uid w pod
  j=$(get job "$name" -n "$n")
  uid=$(jq -er '.metadata.uid' <<<"$j")
  testjson '.metadata.labels["kueue.x-k8s.io/queue-name"]=="default"' <<<"$j"
  testjson ".spec.template.spec.containers[0].resources.requests[\"nvidia.com/gpu\"]==\"$count\"" <<<"$j"
  w=$(get workloads.kueue.x-k8s.io -n "$n" | jq -ce --arg uid "$uid" '
    [.items[]|select(any(.metadata.ownerReferences[]?;.uid==$uid and .kind=="Job" and .controller))]|
    select(length==1)|.[0]|select(.spec.queueName=="default")')
  # Course templates request 2 CPUs and 16 GiB per simulated GPU.
  jq -e --argjson j "$j" --argjson n "$count" '
    .spec.podSets | length==1 and .[0].count==1 and
    (.[0].template.spec.containers | length==1 and
      .[0].resources.requests==$j.spec.template.spec.containers[0].resources.requests and
      .[0].resources.requests=={cpu:($n*2|tostring),memory:(($n*16|tostring)+"Gi"),"nvidia.com/gpu":($n|tostring)})' <<<"$w" >/dev/null
  case $state in
    complete)
      testjson 'any(.status.conditions[]?;.type=="Complete" and .status=="True")' <<<"$j"
      testjson 'any(.status.conditions[]?;.type=="Finished" and .status=="True")' <<<"$w"; return;;
    WaitingForQuota|Misconfigured|NoMatchingFlavor)
      testjson '.spec.suspend==true' <<<"$j"
      testjson ".status.admission==null and any(.status.conditions[]?;.type==\"QuotaReserved\" and .status==\"False\" and .reason==\"$state\")" <<<"$w"
      get pods -n "$n" -l "batch.kubernetes.io/controller-uid=$uid" | testjson '.items|length==0'
      return;;
  esac
  testjson '.spec.suspend==false' <<<"$j"
  jq -e --arg q "$n-cq" --arg model "gpu-$model" --arg count "$count" '
    def yes($t):any(.status.conditions[]?;.type==$t and .status=="True");
    yes("QuotaReserved") and yes("Admitted") and .status.admission.clusterQueue==$q and
    (.status.admission.podSetAssignments[0]|.flavors["nvidia.com/gpu"]==$model and .resourceUsage["nvidia.com/gpu"]==$count)' <<<"$w" >/dev/null
  if [[ $state == admitted ]]; then return; fi
  pod=$(get pods -n "$n" -l "batch.kubernetes.io/controller-uid=$uid" | jq -ce --arg uid "$uid" '
    .items|select(length==1)|.[0]|select(any(.metadata.ownerReferences[]?;.uid==$uid and .controller))')
  testjson ".spec.nodeSelector[\"nvidia.com/gpu.product\"]==\"NVIDIA-${model^^}\"" <<<"$pod"
  if [[ $state == pending ]]; then unschedulable <<<"$pod"
  else
    testjson '.status.phase=="Running" and .spec.nodeName!=null' <<<"$pod"
    get node "$(jq -r .spec.nodeName <<<"$pod")" |
      testjson ".metadata.labels[\"nvidia.com/gpu.product\"]==\"NVIDIA-${model^^}\" and .metadata.annotations[\"kwok.x-k8s.io/node\"]==\"fake\""
  fi
}
blocked(){ get ns tenant-b | testjson '.metadata.labels["labs.kueue.dev/tenant"]=="blocked"'; }
absent(){
  local found
  found=$(k get "$1" "$2" -n "$3" --ignore-not-found -o name)
  [[ -z $found ]]
}
free_gpus(){
  gpu_table | awk -v want="$1" '$1=="TOTAL" && $3==64 && $5==want {ok=1} END{exit !ok}'
}
same(){
  local uid
  uid=$(get job "$2" -n "tenant-$1" | jq -er '.metadata.uid')
  [[ -s "tenant-$1-$2.uid" && $uid == "$(cat "tenant-$1-$2.uid")" ]] ||
    { echo "[FAIL] Expected the original $2 UID, found $uid" >&2; return 1; }
}
plain(){
  local uid
  uid=$(get job train-plain -n tenant-b | jq -er 'select(.spec.suspend==false and
    .metadata.labels["kueue.x-k8s.io/queue-name"]==null and
    .spec.template.spec.containers[0].resources.requests["nvidia.com/gpu"]=="4")|.metadata.uid')
  get workloads.kueue.x-k8s.io -n tenant-b | jq -e --arg id "$uid" '
    all(.items[];all(.metadata.ownerReferences[]?;.uid!=$id))' >/dev/null
  get pods -n tenant-b -l "batch.kubernetes.io/controller-uid=$uid" |
    jq -e --arg id "$uid" 'any(.items[];.status.phase=="Running" and (.spec.nodeName|startswith("gpu-")) and
      any(.metadata.ownerReferences[]?;.controller and .uid==$id))' >/dev/null
}
case "$(jq -r .id course.json)/$1" in
  */environment)
    real_nodes
    kwok_ready
    stages_ready
    gpu_ready
    ./lab check core
    while read -r dep; do
      case $dep in
        tenant-?) ns "${dep: -1}";;
        gpu-*) flavor "${dep#gpu-}";;
        team-a-clusterqueue) cq a 8 a100;;
        team-b-clusterqueue) cq b 8 a100;;
        team-b-h100) cq b 8 h100;;
        team-?-localqueue) lq "${dep:5:1}";;
        *) exit 2;;
      esac
    done < <(jq -r '.deps[]' course.json);;

  00/1) lq a; lq b; cq a 8 a100; cq b 8 a100; usage 0; usage 0 b; gpu_ready;;
  00/2) job a train-a-01 running 8; usage 8; usage 0 b; free_gpus 56;;
  00/3) free_gpus 56; job a train-a-01 running 8; same a train-a-02; job a train-a-02 WaitingForQuota 4; usage 8;;
  00/4) job a train-a-01 running 8; job a train-a-02 WaitingForQuota 4; job b train-b-01 running 4; usage 8; usage 4 b; free_gpus 52;;
  00/5) job a train-a-01 complete 8; job b train-b-01 running 4;;
  00/6) free_gpus 56; same a train-a-02; job a train-a-01 complete 8; job a train-a-02 running 4; job b train-b-01 running 4; usage 4; usage 4 b;;
  00/7) job a train-a-01 complete 8; same a train-a-02; job a train-a-02 complete 4; job b train-b-01 complete 4; usage 0; usage 0 b; free_gpus 64;;
  01/1) real_nodes; gpu_ready; kwok_ready; ./lab check core;;
  01/2) ./lab check webhook;;
  01/3) ./lab check core; get configmaps -n kueue-system | testjson 'any(.items[];.data["controller_manager_config.yaml"]!=null)';;
  01/4) ns a; ns b; flavor a100; cq a 8 a100; lq a; absent localqueue default tenant-b;;
  01/5) plain; usage 0;;
  01/6) plain; job a train-a-01 running 8; usage 8; free_gpus 52;;
  01/7) plain; same a train-default; job a train-default WaitingForQuota 4; usage 8;;
  01/8) same a train-default; job a train-a-01 complete 8; job a train-default running 4; usage 4;;
  02/1) gpu_ready;;
  02/2) flavor a100;;
  02/3) flavor a100; flavor h100;;
  02/4) cq a 16 a100,h100; lq a; dual 0 0;;
  02/5) job a train-a100 running 2; job a train-h100 running 2 h100; dual 2 2;;
  02/6) job a train-auto running 2; dual 4 2;;
  02/7) job a train-invalid NoMatchingFlavor 2; dual 4 2;;
  02/8) absent job train-invalid tenant-a; job a train-corrected running 2; dual 6 2;;
  02/9) job a train-large pending 9; dual 15 2; free_gpus 56;;
  03/1) cq a 8 a100;;
  03/2) lq a; usage 0;;
  03/3) job a train-six running 6; usage 6;;
  03/4) same a train-a-02; job a train-a-02 WaitingForQuota 4; job a train-six running 6; usage 6;;
  03/5) cq a 8 a100; job a train-six running 6; same a train-a-02; job a train-a-02 WaitingForQuota 4; usage 6;;
  03/6) cq a 16 a100; same a train-a-02; job a train-six running 6; job a train-a-02 running 4; usage 10;;
  03/7) job a train-six complete 6; job a train-a-02 running 4; usage 4;;
  03/8) cq a 8 a100; same a train-a-02; job a train-a-02 running 4; usage 4;;
  04/1) ns a; ns b;;
  04/2) lq a; absent localqueue default tenant-b;;
  04/3) lq a; lq b;;
  04/4) job a train-a-02 running 4; job b train-b-01 running 4 h100; usage 4; usage 4 b h100;;
  04/5) blocked; usage 4; usage 4 b h100; job b train-b-01 running 4 h100; job a train-a-02 running 4;;
  04/6) blocked; same b train-b-02; job b train-b-02 Misconfigured 1; job b train-b-01 running 4 h100; usage 4 b h100;;
  04/7) blocked; cq b 8 h100; job b train-b-02 Misconfigured 1;;
  04/8) ns b; same b train-b-02; job b train-b-02 running 1 h100; job b train-b-01 running 4 h100; job a train-a-02 running 4; usage 5 b h100; usage 4;;
  05/1) lq a; cq a 8 a100; usage 0;;
  05/2) job a train-a-01 running 8; usage 8;;
  05/3) same a train-a-02; job a train-a-02 WaitingForQuota 4; usage 8;;
  05/4) same a train-a-02; job a train-a-02 WaitingForQuota 4;;
  05/5) lq a; cq a 8 a100; job a train-a-01 running 8; job a train-a-02 WaitingForQuota 4; usage 8;;
  05/6) job a train-a-01 complete 8;;
  05/7) same a train-a-02; job a train-a-02 admitted 4; usage 4;;
  05/8) same a train-a-02; job a train-a-02 admitted 4; get job train-a-02 -n tenant-a | testjson '.spec.template.spec.nodeSelector["nvidia.com/gpu.product"]=="NVIDIA-A100"';;
  05/9) same a train-a-02; job a train-a-02 running 4; usage 4;;
  05/10) same a train-a-02; job a train-a-01 complete 8; job a train-a-02 complete 4; usage 0; free_gpus 64;;
  *) exit 2;;
esac
