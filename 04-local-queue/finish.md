## Lab complete · 04

A namespace and queue name identify the route. Both pool capacity and namespace eligibility matter.

- ✓ Both defaults are active and point to different pools.
- ✓ A uses four A100s and B four H100s.
- ✓ The original request resumes. B uses five H100s while A keeps four A100s.

Use RBAC to govern submissions, queue edits and namespace label changes. Audit privileged writes. Queue names alone cannot enforce access control.

## Check your understanding

- When would two defaults share quota?
- Why did repairing one label work?

**[Next lab → 05 Job & Workload](https://killercoda.com/kueue/scenario/05-workload)**

The next lab opens in a fresh cluster. Install its prerequisites there.

[All labs](https://killercoda.com/kueue)

---

[Quick Start](https://kueue.sigs.k8s.io/v0.21/docs/getting-started/quick-start/) · [KWOK](https://kwok.sigs.k8s.io/) · [API](https://kueue.sigs.k8s.io/docs/reference/kueue.v1beta2/)
