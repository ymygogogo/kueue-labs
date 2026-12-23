<p align="center"><strong>English</strong> | <a href="https://killercoda.com/kueue/scenario/04-local-queue-zh">中文</a></p>

Both teams want a queue named default with independent backends. Deliver both routes and repair a tenant label incident in about 20 minutes.

Prepare two eight-GPU queues. A uses A100 and B uses H100. Create both tenant entry points yourself.

**Lab** · Two real nodes run Kubernetes, KWOK and Kueue. Eight virtual nodes advertise 64 simulated GPUs. Pods on them run no containers.

```text
tenant-a/default → A100 × 8
tenant-b/default → H100 × 8
```
