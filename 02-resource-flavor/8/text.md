## Correct the model

Replace the suspended Job with a new A100 request. Compare its new UID and the resulting node.

**Before the change**

```
kubectl get job train-invalid -n tenant-a -o custom-columns=UID:.metadata.uid
```{{exec}}

**Apply the change**

```
kubectl delete job train-invalid -n tenant-a --ignore-not-found --cascade=foreground --timeout=90s
kubectl apply -f /opt/kueue-labs/resources/train-corrected.yaml
```{{exec}}

**Check the admission decision**

```
kubectl get job train-corrected -n tenant-a -o json |
  jq '{uid:.metadata.uid,labels:.metadata.labels,suspend:.spec.suspend}'
kubectl get workloads.kueue.x-k8s.io -n tenant-a -o json |
  jq '.items[] | {job:[.metadata.ownerReferences[]? | select(.controller) | .name],
    queue:.spec.queueName,
    conditions:[.status.conditions[]? |
      select(.type=="QuotaReserved" or .type=="Admitted") |
      {type,status,reason,message}],
    flavor:[.status.admission.podSetAssignments[]?.flavors]}'
```{{exec}}

**Inspect with kubectl**

```
kubectl get pods -n tenant-a -l batch.kubernetes.io/job-name=train-corrected -o wide
```{{exec}}

**Expected result**

> The replacement runs on A100. Total usage rises to 8.

Recreating the Job replaces its immutable Pod template. The old Workload is removed with its owner.

The old and new UIDs must differ. This is a replacement, unlike a suspended Job resuming. Compare UIDs even when names match.

**Compare with lab · read only**

`trace ← Job UID` `jobs ← Job UID` 

```
lab trace train-corrected -n tenant-a
lab jobs
```{{exec}}

**Verify**

```
lab check 8
```{{exec}}

**Troubleshooting**

Check that the old Job is gone before submitting again.

---

View full manifests (optional)

**Job · tenant-a train-corrected**

`cat /opt/kueue-labs/resources/train-corrected.yaml`{{exec}}
