<p align="center"><strong>English</strong> | <a href="https://killercoda.com/kueue/scenario/03-cluster-queue-zh">中文</a></p>

Team A needs an eight-A100 concurrency limit. Handle a temporary training peak without resubmitting jobs. Deliver, diagnose and reclaim quota in about 25 minutes.

Prepare tenant-a and gpu-a100. You control the quota.

**Lab** · Two real nodes run Kubernetes, KWOK and Kueue. Eight virtual nodes advertise 64 simulated GPUs. Pods on them run no containers.

```text
tenant-a/default → tenant-a-cq
  gpu-a100 · 128 CPU · 1 TiB · 8 GPU
```
