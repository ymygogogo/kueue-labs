<p align="center"><strong>English</strong> | <a href="https://killercoda.com/kueue/scenario/02-resource-flavor-zh">中文</a></p>

Which cards can this model use? Compare placement, an impossible product request and a single-Pod limit in 20 minutes.

Prepare tenant-a. You create both flavors and the queue.

**Lab** · Two real nodes run Kubernetes, KWOK and Kueue. Eight virtual nodes advertise 64 simulated GPUs. Pods on them run no containers.

```text
nodeLabels → ResourceFlavor
Workload → assigned flavor → Pod node
```
