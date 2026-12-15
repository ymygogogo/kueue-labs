Mark only train for simulated completion. The KWOK Stage reports success, the Job controller records Complete and Kueue marks the Workload Finished. The freed quota can be reused immediately.

```
lab job complete train -n tenant-a
kubectl wait -n tenant-a job/train --for=condition=Complete --timeout=90s
kubectl get workloads -n tenant-a
```{{exec}}

**Expected result**

> train → Complete · Workload Finished=True

**Troubleshooting**

Check that train was Running and inspect the pod-complete Stage with lab inspect stages.

`lab check 9`{{exec}}
