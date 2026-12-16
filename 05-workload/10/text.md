## Reconcile both accounts

Complete the experiment and compare node requests with queue accounting.

```
lab job complete train-a-02 -n tenant-a
lab check 10
lab summary
```{{exec}}

**Expected result**

> Both Jobs completed. USED and RESERVED return to 0. All 64 simulated GPUs are free.

Finished Workloads remain available for audit while releasing their quota.

**Troubleshooting**

Look for another active Job with lab jobs.
