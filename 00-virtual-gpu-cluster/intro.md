<p align="center"><strong>English</strong> | <a href="https://killercoda.com/kueue/scenario/00-virtual-gpu-cluster-zh">中文</a></p>

Two teams need four A100s each. Why can B start ahead of A? Test isolation and automatic recovery in 20 minutes.

Install the controllers and two independent eight-GPU A100 queues. You submit all three Jobs.

**Lab** · Two real nodes run Kubernetes, KWOK and Kueue. Eight virtual nodes advertise 64 simulated GPUs. Pods on them run no containers.

```text
A/default → A100 × 8
B/default → A100 × 8
```
