## Settle both queues

Complete the two remaining Jobs. Check both RESERVED and USED, then the last GPU row.

```
lab job complete train-a-02 -n tenant-a
lab job complete train-b-01 -n tenant-b
lab check 7
lab summary
```{{exec}}

**Expected result**

> Three completed Jobs · both queues 0/8 · 64 GPUs free.

Completed objects remain visible for troubleshooting after their GPU requests stop counting.

**Troubleshooting**

Inspect Jobs and Workloads in both namespaces with lab summary.
