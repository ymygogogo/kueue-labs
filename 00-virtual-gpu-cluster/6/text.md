## Did the original Job resume?

Compare the UID with your earlier note. Wait for the check before reading both budgets.

```
lab check 6
lab trace train-a-02 -n tenant-a
lab jobs
```{{exec}}

**Expected result**

> Same UID · suspended=false · both teams use 4/8.

The original Job resumed without resubmission. A’s usage moved directly from eight to four as observed after reconciliation.

**Troubleshooting**

Compare the old Job UID and current Workload owner. Do not recreate the Job.
