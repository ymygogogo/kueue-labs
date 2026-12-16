## Repair B without resubmitting

Restore B’s label and compare the waiting UID and both teams’ counters.

```
kubectl label ns tenant-b labs.kueue.dev/tenant=tenant-b --overwrite
lab check 8
lab trace train-b-02 -n tenant-b
lab jobs
```{{exec}}

**Expected result**

> The original Job runs on H100. B uses 5/8 and A stays at 4/8.

Kueue can admit the waiting request once the namespace matches again.

**Troubleshooting**

Check both UID and the live label.
