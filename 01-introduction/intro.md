<p align="center"><strong>English</strong> | <a href="https://killercoda.com/ymygogogo/scenario/01-introduction-zh">中文</a></p>

Why does a four-GPU Job have no Pod when 56 GPUs are free? Build a team queue and run two training Jobs in 25–30 minutes.

Install KWOK and Kueue. You will create a flavor, both queues and two Jobs.

**Lab** · Two real nodes run Kubernetes, KWOK and Kueue. Eight virtual nodes advertise 64 simulated GPUs. Pods on them run no containers.

```text
Job → Workload → LocalQueue
default → tenant-a-cq → gpu-a100
Admitted=True → Pod → kube-scheduler
KWOK → Succeeded → quota released
```
