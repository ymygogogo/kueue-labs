## Lab complete · 05

Use UIDs to correlate retries. Check admission, scheduling and completion separately. Simulated success proves controller behavior only.

- ✓ Job UID matches the UID of the Workload owner.
- ✓ Admitted=True · suspend=false · 8 GPUs reserved
- ✓ Pod Succeeded → Job Complete → Workload Finished · usage 0

## Check your understanding

- Why use a UID when two Jobs have the same name over time?
- Which condition proves quota release and which counter confirms it?

[All labs](https://killercoda.com/ymygogogo)

---

[Quick Start](https://kueue.sigs.k8s.io/v0.21/docs/getting-started/quick-start/) · [KWOK](https://kwok.sigs.k8s.io/) · [API](https://kueue.sigs.k8s.io/docs/reference/kueue.v1beta2/)
