## Identify the limiting resource

Combine both requests. Compare CPU, memory and GPU demand with the quota above.

**Read the request and its owner**

```
kubectl get jobs -n tenant-a -o json | jq '.items[].spec.template.spec.containers[].resources.requests'
```{{exec}}

**Inspect with kubectl**

```
kubectl get clusterqueue tenant-a-cq -o json | jq '.status | {flavorsReservation,flavorsUsage}'
kubectl get clusterqueues.kueue.x-k8s.io tenant-a-cq -o json | jq .spec.resourceGroups
```{{exec}}

**Expected result**

> 20 CPU ≤ 128 · 160 GiB ≤ 1 TiB · 10 GPUs > 8.

Only the GPU limit is exceeded. An unchanged reservation of six excludes the waiting Job.

| Resource | Demand | Budget |
|---|---|---|
| CPU | 12 + 8 = 20 | 128 |
| Memory | 96 + 64 = 160 Gi | 1 Ti |
| GPU | 6 + 4 = 10 | 8 |

The optional query joins by Flavor and resource name. BR and BU show borrowed reservation and admitted usage. N/A means unreported. Integer GPU arithmetic cannot parse CPU m or memory Gi.

**Optional · recompute**

```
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
```{{exec}}

**Verify**

```
lab check 5
```{{exec}}

**Troubleshooting**

Compare requests with nominalQuota for each resource.
