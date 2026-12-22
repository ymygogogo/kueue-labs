#!/usr/bin/env bash
# Read live API objects once per table. Correlate by controller UID, never by prefix.
# Preserve TSV for scripts. In narrow interactive terminals show one record at a time.
table_view(){
  local width
  if [[ ! -t 1 ]]; then cat; return; fi
  width=$(stty size </dev/tty 2>/dev/null | awk '{print $2}') || width=80
  align_rows "${width:-80}"
}
align_rows(){
  awk -F '\t' -v cols="$1" '
    {for(i=1;i<=NF;i++){
      cell[NR,i]=$i
      if(length($i)>w[i])w[i]=length($i)
    }}
    END{
      for(i=1;i<=NF;i++) span+=w[i]+2
      if(span-2>cols && NR>1){
        for(r=2;r<=NR;r++){
          for(i=1;i<=NF;i++)printf "%-10s %s\n",cell[1,i],cell[r,i]
          print ""
        }
      }else for(r=1;r<=NR;r++){
        for(i=1;i<NF;i++)printf "%-*s  ",w[i],cell[r,i]
        print cell[r,NF]
      }
    }'
}
quota_table(){
  k get clusterqueues.kueue.x-k8s.io -o json | jq -r '
    def total($list;$name):
      [$list[]? | select(.name==$name) | .resources[] | select(.name=="nvidia.com/gpu") | .total] |
      if length==1 and .[0]!=null then .[0]|tonumber else null end;
    (["QUEUE","FLAVOR","QUOTA","RESERVED","USED","FREE"],
    (.items[] as $q | $q.spec.resourceGroups[].flavors[] as $f |
      $f.resources[] | select(.name=="nvidia.com/gpu") |
      (.nominalQuota|tonumber) as $limit |
      total($q.status.flavorsReservation;$f.name) as $held |
      [$q.metadata.name,$f.name,$limit,
       ($held // "N/A"),(total($q.status.flavorsUsage;$f.name) // "N/A"),
       (if $held==null then "N/A" else $limit-$held end)]))|@tsv'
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
  quota_table | table_view
  job_table jobs | table_view
  job_table workloads | table_view
  gpu_table | table_view
}
