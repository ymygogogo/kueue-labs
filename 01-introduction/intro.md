<p align="center"><strong>English</strong> | <a href="https://killercoda.com/kueue/scenario/01-introduction-zh">中文</a></p>

Who suspends a Job? Compare two unlabeled submissions in 20 minutes and trace the webhook, controller and scheduler.

Use manual setup to inspect the pinned manifests. Start with no tenant queues.

**Lab** · Two real nodes run Kubernetes, KWOK and Kueue. Eight virtual nodes advertise 64 simulated GPUs. Pods on them run no containers.

```text
Job → Webhook → Workload
LocalQueue → ClusterQueue → Flavor
Admitted → Job controller → Pod
kube-scheduler → Node
```
