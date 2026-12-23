## Lab complete · 05

Hand over the UID, latest conditions, verified quota, node and final state.

- ✓ Two Jobs own one Workload each. Only pretraining has an active Pod.
- ✓ The original request has no Pod. All eight cards are reserved.
- ✓ The original four-card job is admitted and bound to A100.
- ✓ Both Jobs completed and both GPU ledgers read zero.

KWOK runs no training. The last check requires a real node.

**On-call checklist**

- No Workload → queue-name, default route, integrations.
- QuotaReserved=False → reason, Flavor, quota, namespace selector.
- Reserved but not admitted → status.admissionChecks.
- Admitted without Pods → Job suspension, events, controllers.
- Unbound → PodScheduled and FailedScheduling.
- Bound but not running → container state, logs and devices.

## Check your understanding

- How do you detect a replacement Job?
- What if a Pod stays Pending after admission?

[All labs](https://killercoda.com/kueue)

---

[Quick Start](https://kueue.sigs.k8s.io/v0.21/docs/getting-started/quick-start/) · [KWOK](https://kwok.sigs.k8s.io/) · [API](https://kueue.sigs.k8s.io/docs/reference/kueue.v1beta2/)
