## Lab complete · 00

A free card can still be outside your budget. Check the queue and the Workload before investigating nodes. Next, find out who suspends a Job.

- ✓ suspended=true · WaitingForQuota · pod=- · A still uses 8/8.
- ✓ A’s second Job stays Queued. B runs with 4/8.
- ✓ Same UID · suspended=false · both teams use 4/8.
- ✓ Three completed Jobs · both queues 0/8 · 64 GPUs free.

## On a real cluster

Run `kubectl get localqueues.kueue.x-k8s.io -A -o wide`. Follow the CQ with `kubectl describe clusterqueue tenant-a-cq`. Compare its GPU totals with Pod requests on the actual node. The node inventory may include unmanaged Jobs.

## Check your understanding

- What evidence rules out a node placement failure?
- Why did B start first? Would a new node raise A’s quota?

**[Next lab → 01 Architecture & Installation](https://killercoda.com/kueue/scenario/01-introduction)**

The next lab opens in a fresh cluster. Install its prerequisites there.

[All labs](https://killercoda.com/kueue)

---

[Quick Start](https://kueue.sigs.k8s.io/v0.21/docs/getting-started/quick-start/) · [KWOK](https://kwok.sigs.k8s.io/) · [API](https://kueue.sigs.k8s.io/docs/reference/kueue.v1beta2/)
