## Lab complete · 04

Queue names have namespace scope. Control edits to membership labels with RBAC. Next, trace one Job by UID.

- ✓ Both default queues are active with distinct targets.
- ✓ A → A100 · B → H100 · each uses 4/8.
- ✓ Misconfigured · no Pod · B still uses 4/8.
- ✓ The original Job runs on H100. B uses 5/8 and A stays at 4/8.

## On a real cluster

Start with `kubectl describe localqueue default -n tenant-b`. Follow the CQ, check Active and compare its namespaceSelector to `kubectl get ns tenant-b --show-labels`. Restrict who can change these labels.

## Check your understanding

- What distinguishes two queues called default?
- Which condition separates a label mismatch from insufficient quota?

**[Next lab → 05 Job & Workload](https://killercoda.com/kueue/scenario/05-workload)**

The next lab opens in a fresh cluster. Install its prerequisites there.

[All labs](https://killercoda.com/kueue)

---

[Quick Start](https://kueue.sigs.k8s.io/v0.21/docs/getting-started/quick-start/) · [KWOK](https://kwok.sigs.k8s.io/) · [API](https://kueue.sigs.k8s.io/docs/reference/kueue.v1beta2/)
