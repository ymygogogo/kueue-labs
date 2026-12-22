## Break the membership label

Set B’s label to blocked without changing its queue or Job. Check the running Pod.

**Apply the change**

```
kubectl label ns tenant-b labs.kueue.dev/tenant=blocked --overwrite
```{{exec}}

**Inspect with kubectl**

```
kubectl get ns tenant-b --show-labels
kubectl get pods -A -l batch.kubernetes.io/job-name -o wide
```{{exec}}

**Expected result**

> The label no longer matches. Both running Jobs continue.

In this experiment the label change does not revoke an existing admission.

**Compare with lab · read only**

`jobs ← Job UID` 

```
lab jobs
```{{exec}}

**Verify**

```
lab check 5
```{{exec}}

**Troubleshooting**

Check the running Job UID before recreating anything.
