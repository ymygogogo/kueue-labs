## Break the membership label

Set B’s label to blocked without changing its queue or Job. Check the running Pod.

```
kubectl label ns tenant-b labs.kueue.dev/tenant=blocked --overwrite
lab check 5
kubectl get ns tenant-b --show-labels
lab jobs
```{{exec}}

**Expected result**

> The label no longer matches. Both running Jobs continue.

In this experiment the label change does not revoke an existing admission.

**Troubleshooting**

Check the running Job UID before recreating anything.
