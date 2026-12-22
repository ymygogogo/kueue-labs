## Compare a nine-GPU Pod

A100 has ten cards left in quota. Ask for nine in one Pod. Compare ADMITTED with the Pod event.

**Try it yourself** · Would another eight-GPU node help this single Pod? Which request could you change?

**Apply the change**

```
kubectl apply -f /opt/kueue-labs/resources/train-large.yaml
```{{exec}}

**Check the admission decision**

```
kubectl get workloads.kueue.x-k8s.io -A -o json | jq '
  .items[] | {name:.metadata.name, queue:.spec.queueName,
    conditions:[.status.conditions[]? | {type,status,reason,message}],
    assignments:.status.admission.podSetAssignments}'
kubectl get clusterqueues.kueue.x-k8s.io -o json | jq -c '
  .items[] | .metadata.name as $cq |
  .status | {flavorsReservation,flavorsUsage} | to_entries[] |
  .key as $ledger | .value[]? | .name as $flavor |
  .resources[] | select(.name=="nvidia.com/gpu") |
  [$cq,$flavor,$ledger,.total]'
```{{exec}}

**Inspect with kubectl**

```
kubectl get pods -A -o json | jq -r '
  .items[] | select(.spec.nodeName and
    .status.phase!="Succeeded" and .status.phase!="Failed") |
  . as $p | .spec.containers[] |
  .resources.requests["nvidia.com/gpu"] // empty |
  [$p.metadata.name,$p.spec.nodeName,.] | @tsv'
kubectl describe pods -n tenant-a -l batch.kubernetes.io/job-name=train-large
```{{exec}}

**Expected result**

> Admitted=True · Pod Pending · Insufficient nvidia.com/gpu. 17 admitted, 8 bound.

Quota is enough but a single Pod cannot split across nodes. This time there is a Pod to diagnose.

Selected fields

```text
PodScheduled  False  Unschedulable
Insufficient nvidia.com/gpu
```

A100 usage = 6 + 9 = 15. H100 usage = 2. Of 17 admitted GPUs, eight are bound and nine belong to the unscheduled Pod. Look for `PodScheduled=False` and the scheduling message.

**Compare with lab · read only**

`trace ← Job UID` `gpu ← Node + Pod requests` 

```
lab trace train-large -n tenant-a
lab gpu
```{{exec}}

**Verify**

```
lab check 9
```{{exec}}

**Troubleshooting**

Check PodScheduled and compare single-node allocatable with the request.

---

View full manifests (optional)

**Job · tenant-a train-large**

`cat /opt/kueue-labs/resources/train-large.yaml`{{exec}}
