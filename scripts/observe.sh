#!/usr/bin/env bash
# Read live API objects once per table. Correlate by controller UID, never by prefix.
quota_table(){
  k get clusterqueues.kueue.x-k8s.io -o json | jq -r '
    def total($list;$name):
      [$list[]? | select(.name==$name) | .resources[] | select(.name=="nvidia.com/gpu") | .total|tonumber] | add // 0;
    (["QUEUE","FLAVOR","QUOTA","RESERVED","USED","FREE"],
    (.items[] as $q | $q.spec.resourceGroups[].flavors[] as $f |
      $f.resources[] | select(.name=="nvidia.com/gpu") |
      (.nominalQuota|tonumber) as $limit |
      total($q.status.flavorsReservation;$f.name) as $held |
      [$q.metadata.name,$f.name,$limit,$held,total($q.status.flavorsUsage;$f.name),$limit-$held]))|@tsv'
}
job_table(){
  local mode=$1 name=${2:-} ns=${3:-}
  local -a scope=(-A)
  if [[ $mode == trace ]]; then
    [[ $name =~ ^[a-z0-9-]+$ && $ns =~ ^tenant-[abc]$ ]] || { echo 'Usage: lab trace JOB -n NAMESPACE' >&2; return 2; }
    scope=(-n "$ns")
  fi
  k get jobs.batch,workloads.kueue.x-k8s.io,pods "${scope[@]}" -o json |
    jq -r --arg mode "$mode" --arg name "$name" '
      def owned($id): any(.metadata.ownerReferences[]?; .kind=="Job" and .controller and .uid==$id);
      def cond($type): [.status.conditions[]? | select(.type==$type)][0];
      def yes($type): cond($type).status=="True";
      .items as $all |
      [$all[] | select(.kind=="Job" and (.metadata.namespace|test("^tenant-[abc]$")) and
        ($name=="" or .metadata.name==$name)) as $j |
        $j.metadata.uid as $uid |
        ([$all[]|select(.kind=="Workload" and owned($uid))][0]) as $w |
        ([$all[]|select(.kind=="Pod" and owned($uid))]|sort_by(.metadata.creationTimestamp)|last) as $p |
        ($w|cond("QuotaReserved")) as $r |
        {ns:$j.metadata.namespace, job:$j.metadata.name, uid:$uid,
         gpu:([$j.spec.template.spec.containers[].resources.requests["nvidia.com/gpu"]//"0"|tonumber]|add),
         suspended:$j.spec.suspend, workload:($w.metadata.name//"-"), queue:($w.spec.queueName//"-"),
         reserved:($r.status//"-"), reason:($r.reason//"-"), admitted:($w|cond("Admitted").status//"-"),
         flavor:($w.status.admission.podSetAssignments[0].flavors["nvidia.com/gpu"]//"-"),
         pod:($p.status.phase//"-"), node:($p.spec.nodeName//"-"),
         state:(if ($j|yes("Complete")) then "Completed" elif ($j|yes("Failed")) then "Failed"
           elif $j.spec.suspend and $r.reason=="WaitingForQuota" then "Queued"
           elif $j.spec.suspend then "Suspended" else $p.status.phase//"Starting" end)}] |
      if $mode=="trace" then
        if length!=1 then error("Expected one matching Job") else .[0] | to_entries[] | "\(.key)\t\(.value)" end
      elif $mode=="jobs" then (["TENANT","JOB","GPU","STATE","NODE"],(.[]|[.ns,.job,.gpu,.state,.node]))|@tsv
      else (["JOB","WORKLOAD","ADMITTED","REASON","FLAVOR"],(.[]|[.job,.workload,.admitted,.reason,.flavor]))|@tsv end'
}
summary(){
  quota_table
  job_table jobs
  job_table workloads
  gpu_table
}
