<p align="center"><strong>English</strong> | <a href="https://killercoda.com/ymygogogo/scenario/03-cluster-queue-zh">中文</a></p>

Use 20 minutes to manage a team budget while the virtual cluster has spare capacity.

Prepare tenant-a and gpu-a100. Create the ClusterQueue yourself.

**Lab** · Two real nodes run Kubernetes, KWOK and Kueue. Eight virtual nodes advertise 64 simulated GPUs. Pods on them run no containers.

```text
6 + 4 > 8 → WaitingForQuota
6 + 4 ≤ 16 → Admitted
```
