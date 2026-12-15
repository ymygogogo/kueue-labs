The helper labels only matching running Pods on managed virtual nodes. Expect Pod Succeeded, Job Complete and Workload Finished. Both reserved and admitted GPU totals return to zero.

**Troubleshooting**

Check the pod-complete Stage and Job events if the transition stalls.

```
lab job complete train -n tenant-a
kubectl wait -n tenant-a job/train --for=condition=Complete --timeout=90s
lab jobs
lab status
```{{exec}}

`lab check 4`{{exec}}
