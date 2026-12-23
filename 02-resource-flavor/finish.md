## Lab complete · 02

Read the approved model on the Workload and the actual placement on the Pod.

- ✓ One route serves two Flavors with 16 cards each.
- ✓ Four A100s and two H100s are accounted.
- ✓ Old job removed and replacement admitted. A100 usage is six and H100 usage two.
- ✓ Admission counts 15 A100s and two H100s. Eight GPUs are bound and nine remain unbound.

A single Pod cannot span nodes. Distributed training requires framework support, per-replica requests and communication.

## Check your understanding

- Why would more quota not fix the nine-card Pod?
- Where is the assigned Flavor recorded?

**[Next lab → 03 ClusterQueue](https://killercoda.com/kueue/scenario/03-cluster-queue)**

The next lab opens in a fresh cluster. Install its prerequisites there.

[All labs](https://killercoda.com/kueue)

---

[Quick Start](https://kueue.sigs.k8s.io/v0.21/docs/getting-started/quick-start/) · [KWOK](https://kwok.sigs.k8s.io/) · [API](https://kueue.sigs.k8s.io/docs/reference/kueue.v1beta2/)
