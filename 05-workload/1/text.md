## Check the starting budget

Before the experiment, how many cards can this queue reserve?

**Find the queue in this namespace**

```
kubectl get localqueues.kueue.x-k8s.io -A -o wide
```{{exec}}

**Inspect with kubectl**

```
kubectl describe clusterqueue.kueue.x-k8s.io tenant-a-cq
```{{exec}}

**Expected result**

> tenant-a-cq has eight free A100s.

LocalQueue default routes this namespace to the team budget.

**Compare with lab · read only**

`lab queues` · Lists LocalQueues and ClusterQueues. Follow namespace/name → spec.clusterQueue. The counters count Workloads, not GPUs.

`lab quota` · Per CQ and Flavor, match nvidia.com/gpu by name. QUOTA = nominalQuota. RESERVED and USED are totals from status.flavorsReservation and flavorsUsage. FREE = QUOTA − RESERVED. N/A means unreported.

```
lab queues
lab quota
```{{exec}}

**Verify**

```
lab check 1
```{{exec}}

**Troubleshooting**

Check Active on both queues.
