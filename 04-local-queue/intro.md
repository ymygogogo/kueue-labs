<p align="center"><strong>English</strong> | <a href="https://killercoda.com/ymygogogo/scenario/04-local-queue-zh">中文</a></p>

In 20 minutes, give two teams the same submission interface and diagnose a tenant routing failure.

Prepare two flavors and independent 16-GPU queues. Create namespaces and LocalQueues yourself.

**Lab** · Two real nodes run Kubernetes, KWOK and Kueue. Eight virtual nodes advertise 64 simulated GPUs. Pods on them run no containers.

```text
tenant-a/default → tenant-a-cq → A100
tenant-b/default → tenant-b-cq → H100
```
