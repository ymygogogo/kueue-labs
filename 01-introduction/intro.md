<p align="center"><strong>English</strong> | <a href="https://killercoda.com/kueue/scenario/01-introduction-zh">中文</a></p>

Onboard training jobs in about 25 minutes. Audit installation, dry-run admission and test default queue behavior.

Use manual setup to inspect the pinned manifests. Start with no tenant queues.

**Lab** · Two real nodes run Kubernetes, KWOK and Kueue. Eight virtual nodes advertise 64 simulated GPUs. Pods on them run no containers.

```text
API → Webhook → Job
  → Workload → Admission
  → Job controller → Pod → Scheduler
```
