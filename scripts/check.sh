#!/usr/bin/env bash
set -euo pipefail
k(){ kubectl --request-timeout=4s "$@"; }
get(){ k get "$@" -o json; }
testjson(){ jq -e "$1" >/dev/null; }
ns(){ get ns "tenant-$1" | jq -e --arg n "tenant-$1" '.metadata.labels["labs.kueue.dev/tenant"]==$n' >/dev/null; }
active='any(.status.conditions[]?;.type=="Active" and .status=="True")'
cq(){
  get clusterqueue "tenant-$1-cq" | jq -e --arg tenant "tenant-$1" --arg flavor "${3:-standard}" --arg quota "$2" "
    $active and .spec.namespaceSelector.matchLabels[\"labs.kueue.dev/tenant\"]==\$tenant and
    (.spec.resourceGroups[0].flavors[0]|.name==\$flavor and .resources[0].name==\"cpu\" and .resources[0].nominalQuota==\$quota)" >/dev/null
}
lq(){
  get localqueue default -n "tenant-$1" | testjson "$active and .spec.clusterQueue==\"tenant-$1-cq\""
}
usage(){
  get clusterqueue tenant-a-cq | jq -e --argjson expected "$1" '
    def milli: if endswith("m") then rtrimstr("m")|tonumber else tonumber*1000 end;
    .status|[.flavorsUsage,.flavorsReservation]|all(.[];[.[]?.resources[]?|select(.name=="cpu")|.total|milli]|add//0|.==$expected)' >/dev/null
}
job(){
  local n=tenant-$1 name=$2 state=$3 j uid w pod
  j=$(get job "$name" -n "$n")
  uid=$(jq -er '.metadata.uid' <<<"$j")
  testjson '.metadata.labels["kueue.x-k8s.io/queue-name"]=="default"' <<<"$j"
  local cpu=200m
  if [[ $name == first || $name == second ]]; then cpu=300m; fi
  jq -e --arg cpu "$cpu" '.spec.template.spec.containers[0].resources.requests.cpu==$cpu' <<<"$j" >/dev/null
  w=$(get workloads.kueue.x-k8s.io -n "$n" | jq -ce --arg uid "$uid" '[.items[]|select(any(.metadata.ownerReferences[]?;.uid==$uid and .kind=="Job"))]|select(length==1)|.[0]|select(.spec.queueName=="default")')
  case $state in
    owned) return;;
    complete)
      testjson 'any(.status.conditions[]?;.type=="Complete" and .status=="True")' <<<"$j"
      testjson 'any(.status.conditions[]?;.type=="Finished" and .status=="True")' <<<"$w"; return;;
    waiting|blocked)
      testjson '.spec.suspend==true' <<<"$j"
      testjson '.status.admission==null and any(.status.conditions[]?;.type=="QuotaReserved" and .status=="False")' <<<"$w"
      if [[ $state == waiting ]]; then
        testjson 'any(.status.conditions[]?;.type=="QuotaReserved" and .reason=="WaitingForQuota")' <<<"$w"
      fi
      return;;
  esac
  testjson '.spec.suspend==false' <<<"$j"
  jq -e --arg q "$n-cq" 'def yes($t):any(.status.conditions[]?;.type==$t and .status=="True");
    yes("QuotaReserved") and yes("Admitted") and .status.admission.clusterQueue==$q' <<<"$w" >/dev/null
  if [[ $state == admitted ]]; then return; fi
  pod=$(get pods -n "$n" -l "batch.kubernetes.io/controller-uid=$uid" | jq -ce '.items[0]//empty')
  if [[ $state == gpu || $state == mismatch ]]; then
    testjson '.status.admission.podSetAssignments[0].flavors.cpu=="gpu-a100"' <<<"$w"
    testjson '.spec.nodeSelector["labs.kueue.dev/accelerator"]=="a100"' <<<"$pod"
  fi
  if [[ $state == mismatch ]]; then
    testjson 'any(.status.conditions[]?;.type=="PodScheduled" and .reason=="Unschedulable" and (.message|test("selector|affinity";"i")))' <<<"$pod"
  else
    testjson '.status.phase=="Running" and .spec.nodeName!=null' <<<"$pod"
    if [[ $state == gpu ]]; then
      get node "$(jq -r .spec.nodeName <<<"$pod")" | testjson '.metadata.labels["labs.kueue.dev/accelerator"]=="a100"'
    fi
  fi
}
worker(){ get nodes -l '!node-role.kubernetes.io/control-plane' | jq -e --arg model "$1" '.items|length==1 and .[0].metadata.labels["labs.kueue.dev/accelerator"]==$model' >/dev/null; }
case $1 in
  environment)
    ./lab check core
    while read -r dep; do
      case $dep in
        a|b) ns "$dep";;
        standard) get resourceflavor standard | testjson '(.spec.nodeLabels//{})=={}';;
        cq-?) cq "${dep: -1}" 500m;;
        lq-?) lq "${dep: -1}";;
        *) exit 2;;
      esac
    done < <(jq -r '.deps[]' course.json)
    exit 0;;
esac
case "$(jq -r .id course.json)/$1" in
  01/1) ./lab check core; get configmaps -n kueue-system | testjson 'any(.items[];.data["controller_manager_config.yaml"]!=null)';;
  01/2) ./lab check core; k explain clusterqueue.spec --api-version=kueue.x-k8s.io/v1beta2 >/dev/null;;
  01/3) get resourceflavor standard | testjson '(.spec.nodeLabels//{})=={}';;
  02/1) worker a100;;
  02/2) get resourceflavor gpu-a100 | testjson '.spec.nodeLabels["labs.kueue.dev/accelerator"]=="a100"';;
  02/3) cq a 500m gpu-a100; job a training gpu;;
  02/4) worker h100; job a probe mismatch;;
  02/5) worker a100; job a probe gpu;;
  03/1) cq a 500m;;
  03/2) job a first admitted; usage 300;;
  03/3) cq a 500m; job a first admitted; job a second waiting; usage 300;;
  03/4) cq a 800m; job a first admitted; job a second admitted; usage 600;;
  04/1) ns a; ns b; lq a; lq b;;
  04/2) job a training admitted; job b training admitted;;
  04/3) cq b 500m; lq b; job b training admitted; get ns tenant-b | testjson '.metadata.labels["labs.kueue.dev/tenant"]=="blocked"'; job b probe blocked;;
  04/4) ns b; job b probe admitted;;
  05/1) job a training owned;;
  05/2) job a training admitted; usage 200;;
  05/3) job a training running;;
  05/4) job a training complete; usage 0;;
  *) exit 2;;
esac
