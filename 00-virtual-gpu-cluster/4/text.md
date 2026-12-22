## Change only the tenant

Submit the same demand under B’s default queue. Does the older request in A block it?

**Apply the change**

```
kubectl apply -f /opt/kueue-labs/resources/train-b-01.yaml
```{{exec}}

**Check the admission decision**

```
kubectl get workloads.kueue.x-k8s.io -A -o json | jq '
  .items[] | {name:.metadata.name, queue:.spec.queueName,
    conditions:[.status.conditions[]? | {type,status,reason,message}],
    assignments:.status.admission.podSetAssignments}'
```{{exec}}

**Inspect with kubectl**

```
kubectl get pods -A -o json | jq -r '
  .items[] | select(.spec.nodeName and
    .status.phase!="Succeeded" and .status.phase!="Failed") |
  . as $p | .spec.containers[] |
  .resources.requests["nvidia.com/gpu"] // empty |
  [$p.metadata.name,$p.spec.nodeName,.] | @tsv'
kubectl get clusterqueues.kueue.x-k8s.io -o json | jq -c '
  .items[] | .metadata.name as $cq |
  .status | {flavorsReservation,flavorsUsage} | to_entries[] |
  .key as $ledger | .value[]? | .name as $flavor |
  .resources[] | select(.name=="nvidia.com/gpu") |
  [$cq,$flavor,$ledger,.total]'
```{{exec}}

**Expected result**

> A’s second Job stays Queued. B runs with 4/8.

The two ClusterQueues account independently. Both select A100, so the difference comes from the tenant budget.

Both request A100. B uses its own four cards. The 12 bound requests leave 52 free. Neither borrowing nor priority is needed.

**Compare with lab · read only**

`lab workloads` · Matches Workloads to tenant Jobs by controller UID. ADMITTED comes from Admitted, REASON from QuotaReserved, FLAVOR from the first PodSet assignment.

`jobs ← Job UID` `quota ← CQ status` 

```
lab jobs
lab quota
lab workloads
```{{exec}}

**Verify**

```
lab check 4
```{{exec}}

**Troubleshooting**

Run `kubectl get localqueues.kueue.x-k8s.io -A` and verify the two different CQ targets.

---

View full manifests (optional)

**Job · tenant-b train-b-01**

`cat /opt/kueue-labs/resources/train-b-01.yaml`{{exec}}
