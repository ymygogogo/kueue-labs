<p align="center"><strong>English</strong> | <a href="https://killercoda.com/kueue/scenario/03-cluster-queue-zh">中文</a></p>

Can you unblock a waiting Job without stopping the running one? Change one team budget in 20 minutes.

Prepare tenant-a and gpu-a100. You control the quota.

**Lab** · Two real nodes run Kubernetes, KWOK and Kueue. Eight virtual nodes advertise 64 simulated GPUs. Pods on them run no containers.

```text
6 + 4 > 8 → WaitingForQuota
6 + 4 ≤ 16 → Admitted
```
