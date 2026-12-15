Leave four untouched. Compare its UID with your earlier result. Follow the new admission through to a bound Pod and count how many cards remain in the team budget.

```
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPENDED:.spec.suspend
kubectl get pods -n tenant-a -o wide
kubectl describe clusterqueue tenant-a-cq
lab gpu
```{{exec}}

**Expected result**

> Same UID · suspend=false · four Running · 4/8 GPUs in use

**Troubleshooting**

If it still waits, check Finished on train and QuotaReserved on four. Look at the queue events.

`lab check 10`{{exec}}
