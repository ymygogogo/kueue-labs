## Fill A’s queue

Use queue-name=default for A’s eight-GPU Job. Find its Workload, admission and bound node.

**Apply the change**

```
kubectl apply -f /opt/kueue-labs/resources/train-a-01.yaml
```{{exec}}

**Read the request and its owner**

```
kubectl get nodes \
  -o custom-columns='NODE:.metadata.name,GPU:.status.allocatable.nvidia\.com/gpu,MODEL:.metadata.labels.nvidia\.com/gpu\.product'
kubectl get pods -A -o json | jq -r '
  .items[] | select(.spec.nodeName and
    .status.phase!="Succeeded" and .status.phase!="Failed") |
  . as $p | .spec.containers[] |
  .resources.requests["nvidia.com/gpu"] // empty |
  [$p.metadata.name,$p.spec.nodeName,.] | @tsv'
```{{exec}}

**Inspect with kubectl**

```
kubectl get clusterqueues.kueue.x-k8s.io -o json | jq -c '
  .items[] | .metadata.name as $cq |
  .status | {flavorsReservation,flavorsUsage} | to_entries[] |
  .key as $ledger | .value[]? | .name as $flavor |
  .resources[] | select(.name=="nvidia.com/gpu") |
  [$cq,$flavor,$ledger,.total]'
```{{exec}}

**Expected result**

> A uses 8/8 while the nodes have 12 requested GPUs in total.

The extra four are B’s ordinary Job. Node demand can exceed Kueue usage.

**Compare with lab · read only**

`lab gpu` · Per virtual node, TOTAL is allocatable. REQUESTED sums regular container GPU requests of bound, unfinished Pods. FREE subtracts those requests. This estimates room, not utilization.

`trace ← Job UID` 

```
lab trace train-a-01 -n tenant-a
lab gpu
```{{exec}}

**Verify**

```
lab check 6
```{{exec}}

**Troubleshooting**

Inspect `kubectl get jobs -A --show-labels` for Jobs running outside these queues.

---

View full manifests (optional)

**Job · tenant-a train-a-01**

`cat /opt/kueue-labs/resources/train-a-01.yaml`{{exec}}
