## Connect the submission queue

Connect tenant-a/default. Predict whether adding an entry point changes the budget.

**Apply the change**

```
kubectl apply -f /opt/kueue-labs/resources/team-a-localqueue.yaml
```{{exec}}

**Inspect with kubectl**

```
kubectl get localqueues.kueue.x-k8s.io -A -o wide
kubectl get clusterqueues.kueue.x-k8s.io -o json | jq -c '
  .items[] | .metadata.name as $cq |
  .status | {flavorsReservation,flavorsUsage} | to_entries[] |
  .key as $ledger | .value[]? | .name as $flavor |
  .resources[] | select(.name=="nvidia.com/gpu") |
  [$cq,$flavor,$ledger,.total]'
```{{exec}}

**Expected result**

> The budget remains 8, with zero reserved.

A LocalQueue routes requests to the ClusterQueue that owns the budget.

**Compare with lab · read only**

`lab queues` · Lists LocalQueues and ClusterQueues. Follow namespace/name → spec.clusterQueue. The counters count Workloads, not GPUs.

`quota ← CQ status` 

```
lab queues
lab quota
```{{exec}}

**Verify**

```
lab check 2
```{{exec}}

**Troubleshooting**

Compare spec.clusterQueue with tenant-a-cq.

---

View full manifests (optional)

**LocalQueue · tenant-a default**

`cat /opt/kueue-labs/resources/team-a-localqueue.yaml`{{exec}}
