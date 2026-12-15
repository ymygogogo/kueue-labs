## Lab complete · 04

Audit who can change namespace labels and queue bindings. Use Kubernetes RBAC alongside Kueue policies.

- ✓ A → 8 A100 GPUs · B → 8 H100 GPUs
- ✓ test-b → Misconfigured · train-b still Running
- ✓ test-b → Running · tenant A uses 8 and B uses 9

## Check your understanding

- Why can both teams use the same queue name?
- Which label controls membership and who should be allowed to edit it?

**[Next lab → 05 Job & Workload](https://killercoda.com/ymygogogo/scenario/05-workload)**

The next lab opens in a fresh cluster. Install its prerequisites there.

[All labs](https://killercoda.com/ymygogogo)

---

[Quick Start](https://kueue.sigs.k8s.io/v0.21/docs/getting-started/quick-start/) · [KWOK](https://kwok.sigs.k8s.io/) · [API](https://kueue.sigs.k8s.io/docs/reference/kueue.v1beta2/)
