## Verify admission

Compare the original UID and check both conditions. These transitions can happen too fast to see separately.

```
lab check 7
lab trace train-a-02 -n tenant-a
lab quota
```{{exec}}

**Expected result**

> Same UID, reserved=True, admitted=True, USED=4.

Without extra admission checks a reservation can lead directly to admission.

**Troubleshooting**

Check the first Workload has finished.
