## Read the two budgets

A and B share nodes. Can A spend B’s idle budget? Find the two routes first, then count cards.

`-A` spans namespaces. Without it you see only the current namespace. `default` here names a LocalQueue (LQ). Read CLUSTERQUEUE to find its cluster-wide budget (CQ). `-o wide` adds columns, it cannot convert counts to cards.

**Find the queue in this namespace**

```
kubectl get localqueues.kueue.x-k8s.io -A -o wide
```{{exec}}

**Compare the two GPU totals**

```
kubectl describe clusterqueue.kueue.x-k8s.io tenant-a-cq
```{{exec}}

**Inspect with kubectl**

```
kubectl get nodes \
  -o custom-columns='NODE:.metadata.name,GPU:.status.allocatable.nvidia\.com/gpu,MODEL:.metadata.labels.nvidia\.com/gpu\.product'
kubectl get pods -A -l batch.kubernetes.io/job-name -o wide
```{{exec}}

**Expected result**

> 64 GPUs, 32 A100. Both queues use 0/8.

Expect `tenant-a/default → tenant-a-cq` and `tenant-b/default → tenant-b-cq`. In describe, follow gpu-a100 → Resources → nvidia.com/gpu. Compare Nominal Quota with both status totals. The final query lists Pods carrying a Job label and starts empty.

Selected fields

```text
NAMESPACE  NAME     CLUSTERQUEUE
tenant-a   default  tenant-a-cq
tenant-b   default  tenant-b-cq
```

**Compare with lab · read only**

`lab gpu` · Per virtual node, TOTAL is allocatable. REQUESTED sums regular container GPU requests of bound, unfinished Pods. FREE subtracts those requests. This estimates room, not utilization.

`lab quota` · Per CQ and Flavor, match nvidia.com/gpu by name. QUOTA = nominalQuota. RESERVED and USED are totals from status.flavorsReservation and flavorsUsage. FREE = QUOTA − RESERVED. N/A means unreported.

`lab queues` · Lists LocalQueues and ClusterQueues. Follow namespace/name → spec.clusterQueue. The counters count Workloads, not GPUs.

```
lab gpu
lab quota
lab queues
```{{exec}}

**Verify**

```
lab check 1
```{{exec}}

**Troubleshooting**

Check that both queues use gpu-a100 and have an active default LocalQueue.
