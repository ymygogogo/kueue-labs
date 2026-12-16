<p align="center"><strong>English</strong> | <a href="https://killercoda.com/kueue/scenario/00-virtual-gpu-cluster-zh">中文</a></p>

Why can Team B start a four-GPU Job while Team A waits for the same model? Test two independent queues in 10–15 minutes.

Install the controllers and two independent eight-GPU A100 queues. You submit all three Jobs.

**Lab** · Two real nodes run Kubernetes, KWOK and Kueue. Eight virtual nodes advertise 64 simulated GPUs. Pods on them run no containers.

```text
Team A → 8 A100  |  Team B → 8 A100
Cohort = none
```
