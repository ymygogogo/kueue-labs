The helper labels only matching running Pods on managed virtual nodes. Expect Pod Succeeded, Job Complete and Workload Finished. Both reserved and admitted GPU totals return to zero.

```
lab job complete train -n tenant-a
kubectl wait -n tenant-a job/train --for=condition=Complete --timeout=90s
lab jobs
lab status
```{{exec}}

**Expected result**

> Pod Succeeded → Job Complete → Workload Finished · usage 0

**Troubleshooting**

Check the pod-complete Stage and Job events if the transition stalls.

`lab check 4`{{exec}}
