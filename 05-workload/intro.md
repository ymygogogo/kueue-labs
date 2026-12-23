<p align="center"><strong>English</strong> | <a href="https://killercoda.com/kueue/scenario/05-workload-zh">中文</a></p>

A ticket names only tenant-a and train-a-02. Trace submission through placement and collect reproducible evidence in about 25 minutes.

Prepare one eight-GPU A100 queue. You create the competing Jobs and simulate both exits.

**Lab** · Two real nodes run Kubernetes, KWOK and Kueue. Eight virtual nodes advertise 64 simulated GPUs. Pods on them run no containers.

```text
Job UID → Workload → admission
Job UID → Pod → nodeName
```
