<p align="center"><strong>English</strong> | <a href="https://killercoda.com/ymygogogo/scenario/05-workload-zh">中文</a></p>

After a training Job is recreated, which Workload belongs to this run? Trace its UID, admission, node binding and quota release in 20 minutes.

Prepare tenant-a, gpu-a100, an 8-GPU pool and its default queue.

**Lab** · Two real nodes run Kubernetes, KWOK and Kueue. Eight virtual nodes advertise 64 simulated GPUs. Pods on them run no containers.

```text
Job UID → Workload ownerReferences
Admitted → Running → Finished
```
