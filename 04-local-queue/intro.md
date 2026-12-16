<p align="center"><strong>English</strong> | <a href="https://killercoda.com/kueue/scenario/04-local-queue-zh">中文</a></p>

How do two teams use default and still land on different GPUs? Break one tenant label and repair it in 20 minutes.

Prepare two eight-GPU queues. A uses A100 and B uses H100. Create both tenant entry points yourself.

**Lab** · Two real nodes run Kubernetes, KWOK and Kueue. Eight virtual nodes advertise 64 simulated GPUs. Pods on them run no containers.

```text
tenant-a/default → tenant-a-cq → A100
tenant-b/default → tenant-b-cq → H100
```
