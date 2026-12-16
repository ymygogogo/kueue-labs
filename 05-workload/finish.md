## Lab complete · 05

Use the Job UID to follow ownership, Workload conditions to explain admission and the Pod to prove placement. In production monitor queue delay separately from startup delay.

- ✓ suspended=true, WaitingForQuota, pod=-.
- ✓ Same UID, reserved=True, admitted=True, USED=4.
- ✓ The original Job owns a Running Pod on an A100 node.
- ✓ Both Jobs completed. USED and RESERVED return to 0. All 64 simulated GPUs are free.

## Check your understanding

- Why can a Job exist without a Pod?
- How can you prove the same Job resumed?

[All labs](https://killercoda.com/kueue)

---

[Quick Start](https://kueue.sigs.k8s.io/v0.21/docs/getting-started/quick-start/) · [KWOK](https://kwok.sigs.k8s.io/) · [API](https://kueue.sigs.k8s.io/docs/reference/kueue.v1beta2/)
