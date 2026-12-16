## Finish pretraining

Signal success on the blocking Pod only. Leave the waiting Job untouched.

```
lab job complete train-a-01 -n tenant-a
lab check 6
kubectl get job,workload -n tenant-a
```{{exec}}

**Expected result**

> The first Job is Complete and its Workload is Finished.

KWOK updates Pod status. The Job controller and Kueue reconcile asynchronously.

**Troubleshooting**

Check the first Pod for Succeeded.
