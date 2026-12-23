## Repair a V100 request

An engineer copied an old template. Find the invalid constraint and submit a corrected request.

### Reproduce the stall

Inspect the hard constraint. Confirm the failure before continuing.

`lab capture` · Wait for the named state and save local evidence tied to this queue and Job. Stop on timeout. No cluster writes.

```
grep product /opt/kueue-labs/resources/train-invalid.yaml
kubectl apply -f /opt/kueue-labs/resources/train-invalid.yaml
lab capture invalid
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
kubectl get workloads.kueue.x-k8s.io -n tenant-a -o json | jq '.items[] |
  {owner:.metadata.ownerReferences[0].name,queue:.spec.queueName,
   conditions:[.status.conditions[]? | {type,status,reason,message}]}'
```{{exec}}

**Expected fields (abridged)**

```text
train-invalid
  QuotaReserved: False
  reason: NoMatchingFlavor
```

train-invalid stays suspended with QuotaReserved=False and reason=NoMatchingFlavor. Note its UID.

### Prove a mismatch

Check nodes, Flavors and Pods.

```
kubectl get nodes -l nvidia.com/gpu.product=NVIDIA-V100
kubectl get resourceflavors -o json | jq '.items[].spec.nodeLabels'
kubectl get pods -n tenant-a -l batch.kubernetes.io/job-name=train-invalid
```{{exec}}

There is no V100. Neither Flavor matches and there is no Pod to schedule.

### Replace only the invalid job

Delete only this exercise’s train-invalid. Inspect the corrected selector before submitting.

```
grep product /opt/kueue-labs/resources/train-corrected.yaml
kubectl delete job train-invalid -n tenant-a --ignore-not-found --cascade=foreground --timeout=90s
kubectl apply -f /opt/kueue-labs/resources/train-corrected.yaml
kubectl wait -n tenant-a --for=jsonpath='{.status.active}'=1 job/train-corrected --timeout=90s
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
kubectl get clusterqueue tenant-a-cq -o json |
  jq '.status | {pendingWorkloads,admittedWorkloads,flavorsReservation,flavorsUsage}'
```{{exec}}

A new UID belongs to train-corrected. A100 usage rises from four to six. Other jobs remain.

**Expected result**

> Old job removed and replacement admitted. A100 usage is six and H100 usage two.

Changing the template and resubmitting creates a new Job identity.

**Troubleshooting**

Distinguish NoMatchingFlavor from WaitingForQuota before changing labels or quota.
