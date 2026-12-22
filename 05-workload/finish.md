## Lab complete · 05

Use the Job UID to follow ownership, Workload conditions to explain admission and the Pod to prove placement. In production monitor queue delay separately from startup delay.

- ✓ suspended=true, WaitingForQuota, pod=-.
- ✓ Same UID, reserved=True, admitted=True, USED=4.
- ✓ The original Job owns a Running Pod on an A100 node.
- ✓ Both Jobs completed. USED and RESERVED return to 0. All 64 simulated GPUs are free.

## On a real cluster

Record the context, namespace, timestamp and Job UID. Replace the example names.

- No Workload → `kubectl describe job train-a-02 -n tenant-a`. Check events, integration scope and queue labels.
- No reservation → `kubectl describe workloads.kueue.x-k8s.io -n tenant-a`. Match owner UID, reason, message, queue and Flavor.
- Reserved but waiting → inspect admission checks and topology.
- Admitted without a Pod → inspect suspend, Job events, RBAC and ResourceQuota.
- Pending → `kubectl describe pods -n tenant-a -l batch.kubernetes.io/job-name=train-a-02`. Read PodScheduled, then image, mount and container errors if bound.
- Complete → verify Finished and both CQ totals. Check other active Jobs before reporting leaked quota.

## Check your understanding

- Why can a Job exist without a Pod?
- How can you prove the same Job resumed?

[All labs](https://killercoda.com/kueue)

---

[Quick Start](https://kueue.sigs.k8s.io/v0.21/docs/getting-started/quick-start/) · [KWOK](https://kwok.sigs.k8s.io/) · [API](https://kueue.sigs.k8s.io/docs/reference/kueue.v1beta2/)
