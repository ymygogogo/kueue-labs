#!/usr/bin/env bash
set -euo pipefail
k(){ kubectl --request-timeout=4s "$@"; }
get(){ k get "$@" -o json; }
testjson(){ jq -e "$1" >/dev/null; }
ns(){ get ns "tenant-$1" | jq -e --arg n "tenant-$1" '.metadata.labels["labs.kueue.dev/tenant"]==$n' >/dev/null; }
active='any(.status.conditions[]?;.type=="Active" and .status=="True")'
source ./gpu.sh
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
    .spec.namespaceSelector.matchLabels["labs.kueue.dev/tenant"]==$tenant and
    (.spec.resourceGroups[0].flavors |
      (map(.name)==($models|split(",")|map("gpu-"+.))) and
      all(.[];any(.resources[];.name=="nvidia.com/gpu" and .nominalQuota==$q)))' <<<"$data" >/dev/null
}
lq(){
  get localqueue default -n "tenant-$1" | testjson "$active and .spec.clusterQueue==\"tenant-$1-cq\""
}
usage(){
  get clusterqueue "tenant-${2:-a}-cq" | jq -e --argjson expected "$1" '
    .status|[.flavorsUsage,.flavorsReservation]|all(.[];
    [.[]?.resources[]?|select(.name=="nvidia.com/gpu")|.total|tonumber]|
    length>0 and add==$expected)' >/dev/null
}
unschedulable(){
  testjson '.status.phase=="Pending" and .spec.nodeName==null and
    any(.status.conditions[]?;.type=="PodScheduled" and .status=="False" and
      .reason=="Unschedulable" and (.message|contains("Insufficient nvidia.com/gpu")))'
}
raw(){
  local data
  data=$(get pod "$1" -n default)
  testjson ".spec.containers[0].resources.requests[\"nvidia.com/gpu\"]==\"$2\" and .spec.nodeSelector[\"kubernetes.io/hostname\"]==\"gpu-a100-01\"" <<<"$data"
  if [[ $3 == pending ]]; then unschedulable <<<"$data"
  else testjson '.status.phase=="Running" and .spec.nodeName=="gpu-a100-01"' <<<"$data"; fi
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
  case $state in
    owned) return;;
    complete)
      testjson 'any(.status.conditions[]?;.type=="Complete" and .status=="True")' <<<"$j"
      testjson 'any(.status.conditions[]?;.type=="Finished" and .status=="True")' <<<"$w"; return;;
    WaitingForQuota|Misconfigured)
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
case "$(jq -r .id course.json)/$1" in
  */environment)
    real_nodes
    kwok_ready
    stages_ready
    gpu_ready
    ./lab check core
    while read -r dep; do
      case $dep in
        a|b) ns "$dep";;
        a100|h100) flavor "$dep";;
        pool) cq a 8 a100;;
        expanded) cq a 16 a100;;
        pool-b) cq b 16 h100;;
        lq-?) lq "${dep: -1}";;
        *) exit 2;;
      esac
    done < <(jq -r '.deps[]' course.json);;
  00/1) real_nodes; kwok_ready; stages_ready; gpu_ready;;
  00/2) raw full 8 running;;
  00/3) raw full 8 running; raw extra 1 pending;;
  00/4) [[ -z $(k get pod full -n default --ignore-not-found -o name) ]]; raw extra 1 running;;
  00/5) ns a; flavor a100; cq a 8 a100; lq a; job a train running 8; usage 8;;
  00/6|05/4) job a train complete 8; usage 0;;
  01/1) ./lab check core; get configmaps -n kueue-system | testjson 'any(.items[];.data["controller_manager_config.yaml"]!=null)';;
  01/2) ./lab check core; k explain clusterqueue.spec --api-version=kueue.x-k8s.io/v1beta2 >/dev/null;;
  01/3) flavor a100;;
  01/4) flavor a100; cq a 8 a100;;
  01/5) ns a; cq a 8 a100; lq a;;
  01/6) job a train owned 8;;
  01/7) job a train running 8; usage 8;;
  01/8) cq a 8 a100; job a train running 8; job a four WaitingForQuota 4; usage 8;;
  01/9) job a train complete 8; job a four owned 4;;
  01/10) cq a 8 a100; job a train complete 8; job a four running 4; usage 4;;
  01/11) job a train complete 8; job a four complete 4; usage 0;;
  02/1) gpu_ready;;
  02/2) flavor a100; flavor h100;;
  02/3) cq a 16 a100,h100; lq a; job a on-a running 2; job a on-h running 2 h100; usage 4;;
  02/4) job a nine pending 9; usage 13;;
  02/5) job a on-a running 2; job a on-h running 2 h100; job a train running 8; usage 12;;
  03/1) cq a 8 a100;;
  03/2) job a six admitted 6; usage 6;;
  03/3) cq a 8 a100; job a six running 6; job a four WaitingForQuota 4; usage 6;;
  03/4) cq a 16 a100; job a six running 6; job a four running 4; usage 10;;
  03/5) job a six complete 6; job a four running 4; usage 4;;
  04/1) ns a; ns b; lq a; lq b;;
  04/2) job a train running 8; job b train-b running 8 h100; usage 8; usage 8 b;;
  04/3) cq b 16 h100; lq b; job b train-b running 8 h100; get ns tenant-b | testjson '.metadata.labels["labs.kueue.dev/tenant"]=="blocked"'; job b test-b Misconfigured 1; usage 8 b;;
  04/4) ns b; job b test-b running 1 h100; usage 9 b; usage 8;;
  05/1) job a train owned 8;;
  05/2) job a train admitted 8; usage 8;;
  05/3) job a train running 8;;
  *) exit 2;;
esac
