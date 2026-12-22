## Lab complete · 03

Increasing quota changed admission without adding hardware. Next, control which teams can reach a queue.

- ✓ RESERVED 6 · USED 6 · FREE 2.
- ✓ WaitingForQuota · USED 6 · FREE 2 · 58 GPUs available on nodes.
- ✓ Both Running · USED 10 · FREE 6 · same UID.
- ✓ QUOTA 8 · USED 4 · FREE 4.

## On a real cluster

Use `kubectl describe clusterqueue tenant-a-cq`. For each Flavor, resource and ledger, excess = max(0, Total − nominalQuota). The borrowed amount is included in Total. borrowingLimit caps borrowing and cannot identify a lender.

**Hypothetical answer** · Before approval BR=4, BU=0. Afterwards both totals reach 12 and each includes four borrowed GPUs. FREE = −4 measures the gap to nominal quota. Never sum BR and BU.

## Check your understanding

- How much quota would be just enough for both Jobs?
- Would raising only the CPU quota help?

**[Next lab → 04 LocalQueue](https://killercoda.com/kueue/scenario/04-local-queue)**

The next lab opens in a fresh cluster. Install its prerequisites there.

[All labs](https://killercoda.com/kueue)

---

[Quick Start](https://kueue.sigs.k8s.io/v0.21/docs/getting-started/quick-start/) · [KWOK](https://kwok.sigs.k8s.io/) · [API](https://kueue.sigs.k8s.io/docs/reference/kueue.v1beta2/)
