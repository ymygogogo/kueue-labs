# @request
kubectl get jobs -n tenant-a -o json | jq '.items[].spec.template.spec.containers[].resources.requests'
# @native
kubectl get clusterqueue tenant-a-cq -o json | jq '.status | {flavorsReservation,flavorsUsage}'
kubectl get clusterqueues.kueue.x-k8s.io tenant-a-cq -o json | jq .spec.resourceGroups
# @advanced
kubectl get clusterqueues.kueue.x-k8s.io -o json | jq -r '
  def gpu($rows;$flavor):
    first($rows[]? | select(.name==$flavor) | .resources[]?
      | select(.name=="nvidia.com/gpu")) // {};
  (["CQ","FLAVOR","QUOTA","RESERVED","USED","FREE","BR","BU"],
   (.items[] as $q | $q.spec.resourceGroups[].flavors[] as $f |
    $f.resources[] | select(.name=="nvidia.com/gpu") |
    (.nominalQuota|tonumber) as $n |
    gpu($q.status.flavorsReservation;$f.name) as $r |
    gpu($q.status.flavorsUsage;$f.name) as $u |
    [$q.metadata.name,$f.name,$n,$r.total,$u.total,
     (if $r.total!=null then $n-($r.total|tonumber) else "N/A" end),
     $r.borrowed,$u.borrowed] | map(. // "N/A"))) | @tsv'
# @verify
lab check 5
