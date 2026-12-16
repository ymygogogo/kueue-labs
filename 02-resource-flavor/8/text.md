## Correct the model

Replace the suspended Job with a new A100 request. Compare its new UID and the resulting node.

```
kubectl delete job train-invalid -n tenant-a --ignore-not-found --cascade=foreground --timeout=90s
kubectl apply -f /opt/kueue-labs/resources/train-corrected.yaml
lab check 8
lab trace train-corrected -n tenant-a
lab jobs
```{{exec}}

**Expected result**

> The replacement runs on A100. Total usage rises to 8.

Recreating the Job replaces its immutable Pod template. The old Workload is removed with its owner.

**Troubleshooting**

Check that the old Job is gone before submitting again.

---

View full manifests (optional)

**Job · tenant-a train-corrected**

`cat /opt/kueue-labs/resources/train-corrected.yaml`{{exec}}
