QuotaReserved records the budget. Admitted lets the Job resume. The scheduler picks a node for the resulting Pod. Compare the flavor in admission with the node in the Pod listing.

```
kubectl describe workloads -n tenant-a
kubectl get pods -n tenant-a -o wide
lab gpu
```{{exec}}

**Expected result**

> QuotaReserved=True · Admitted=True · train Running · FREE 56

**Troubleshooting**

For a suspended Job inspect the Workload. For a Pending Pod inspect PodScheduled and events.

`lab check 7`{{exec}}
