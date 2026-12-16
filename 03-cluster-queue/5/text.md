## Identify the limiting resource

Combine both requests. Compare CPU, memory and GPU demand with the quota above.

```
kubectl get jobs -n tenant-a -o json | jq '.items[].spec.template.spec.containers[].resources.requests'
kubectl get clusterqueue tenant-a-cq -o json | jq '.status | {flavorsReservation,flavorsUsage}'
```{{exec}}

**Expected result**

> 20 CPU ≤ 128 · 160 GiB ≤ 1 TiB · 10 GPUs > 8.

Only the GPU limit is exceeded. An unchanged reservation of six excludes the waiting Job.

**Troubleshooting**

Compare requests with nominalQuota for each resource.

`lab check 5`{{exec}}
