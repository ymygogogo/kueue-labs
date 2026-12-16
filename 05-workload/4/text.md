## Match the owner UID

Find the row whose owner UID matches the Job UID printed first.

```
kubectl get job train-a-02 -n tenant-a -o jsonpath='{.metadata.uid}{"\n"}'
kubectl get workloads -n tenant-a -o custom-columns=NAME:.metadata.name,OWNER:.metadata.ownerReferences[0].uid
```{{exec}}

**Expected result**

> Exactly one Workload belongs to this Job.

A recreated Job may reuse a name. Its UID changes.

**Troubleshooting**

Inspect metadata.ownerReferences on each Workload.

`lab check 4`{{exec}}
