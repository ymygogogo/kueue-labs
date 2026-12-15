## Lab complete · 02

Size single-Pod requests against node capacity as well as pool quota. In production, split a distributed job across compatible workers.

- ✓ on-a → A100 · on-h → H100 · 4 GPUs bound
- ✓ nine → Admitted=True · Pod Pending · 13 admitted vs 4 bound
- ✓ train → Running on A100 · 12 admitted and 12 bound

## Check your understanding

- Why could Kueue admit nine before the scheduler found a node?
- Would doubling the quota make a single nine-GPU Pod fit?

**[Next lab → 03 ClusterQueue](https://killercoda.com/ymygogogo/scenario/03-cluster-queue)**

The next lab opens in a fresh cluster. Install its prerequisites there.

[All labs](https://killercoda.com/ymygogogo)

---

[Quick Start](https://kueue.sigs.k8s.io/v0.21/docs/getting-started/quick-start/) · [KWOK](https://kwok.sigs.k8s.io/) · [API](https://kueue.sigs.k8s.io/docs/reference/kueue.v1beta2/)
