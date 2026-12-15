## Lab complete · 00

Compare PodScheduled with Workload Admitted when capacity looks idle. Use hardware for CUDA, throughput and driver tests.

- ✓ 8 nodes × 8 GPUs = 64. Each model contributes 32.
- ✓ extra → Pending · Unschedulable · 56 GPUs free elsewhere
- ✓ extra → Running · gpu-a100-01 · FREE 7
- ✓ train → Complete · queue usage 0 · FREE 64

## Check your understanding

- Why did extra wait with 56 GPUs free?
- Which component reported Running without a container?

**[Next lab → 01 Kueue Introduction](https://killercoda.com/ymygogogo/scenario/01-introduction)**

The next lab opens in a fresh cluster. Install its prerequisites there.

[All labs](https://killercoda.com/ymygogogo)

---

[Quick Start](https://kueue.sigs.k8s.io/v0.21/docs/getting-started/quick-start/) · [KWOK](https://kwok.sigs.k8s.io/) · [API](https://kueue.sigs.k8s.io/docs/reference/kueue.v1beta2/)
