## Finish the first run

Trigger the simulated exit of train-a-01. Leave both four-GPU Jobs untouched.

```
lab job complete train-a-01 -n tenant-a
lab check 5
kubectl get job,workload -n tenant-a
```{{exec}}

**Expected result**

> train-a-01 Complete · its Workload Finished=True.

KWOK reports Pod success. The Job controller completes the Job and Kueue can reuse the reservation immediately.

**Troubleshooting**

Check lab inspect stages and the pod-complete selector.
