## Return six cards

Finish only the larger Job. Compare the quota and the new usage.

```
lab job complete train-six -n tenant-a
lab check 7
lab quota
lab jobs
```{{exec}}

**Expected result**

> QUOTA 16 · USED 4 · FREE 12.

Completion releases the reservation without changing nominalQuota.

**Troubleshooting**

Look for Finished on the six-GPU Workload.
