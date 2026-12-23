<p align="center"><strong>English</strong> | <a href="https://killercoda.com/kueue/scenario/02-resource-flavor-zh">中文</a></p>

Inference needs H100 while training prefers A100. Build model-specific quota pools and distinguish two stalls in about 25 minutes.

Prepare tenant-a. You create both flavors and the queue.

**Lab** · Two real nodes run Kubernetes, KWOK and Kueue. Eight virtual nodes advertise 64 simulated GPUs. Pods on them run no containers.

```text
A100 × 4 nodes → quota 16
H100 × 4 nodes → quota 16
Each node → 8 GPU
```
