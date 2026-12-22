## Request a missing model

A model config still specifies NVIDIA-V100. Is the failure caused by quota?

**Apply the change**

```
kubectl apply -f /opt/kueue-labs/resources/train-invalid.yaml
```{{exec}}

**Check the admission decision**

```
kubectl get job train-invalid -n tenant-a -o json |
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
kubectl get pods -n tenant-a -l batch.kubernetes.io/job-name=train-invalid -o wide
```{{exec}}

**Expected result**

> NoMatchingFlavor · no Pod · total usage stays at 6.

Neither flavor satisfies the selector. More A100 quota would leave the mismatch intact.

NoMatchingFlavor arises before reservation. No Pod exists, so node scheduling events cannot explain this failure.

**Compare with lab · read only**

`trace ← Job UID` 

```
lab trace train-invalid -n tenant-a
```{{exec}}

**Verify**

```
lab check 7
```{{exec}}

**Troubleshooting**

Read the QuotaReserved message on the invalid Workload.

---

View full manifests (optional)

**Job · tenant-a train-invalid**

`cat /opt/kueue-labs/resources/train-invalid.yaml`{{exec}}
