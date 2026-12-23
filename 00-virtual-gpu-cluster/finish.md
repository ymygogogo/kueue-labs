## Lab complete · 00

Identify the queue that owns the budget before checking Pod placement.

- ✓ A uses eight and B uses zero. The cluster has 56 unrequested cards.
- ✓ A waits while B starts. The pools use eight and four.
- ✓ All three Jobs finish, both totals return to zero and all 64 cards are free.

Real utilization requires device telemetry. Usage here counts admitted requests. KWOK runs no training.

## Check your understanding

- Why could B start first?
- How can you rule out recreation?

**[Next lab → 01 Architecture & Installation](https://killercoda.com/kueue/scenario/01-introduction)**

The next lab opens in a fresh cluster. Install its prerequisites there.

[All labs](https://killercoda.com/kueue)

---

[Quick Start](https://kueue.sigs.k8s.io/v0.21/docs/getting-started/quick-start/) · [KWOK](https://kwok.sigs.k8s.io/) · [API](https://kueue.sigs.k8s.io/docs/reference/kueue.v1beta2/)
