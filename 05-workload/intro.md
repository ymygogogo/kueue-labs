<p align="center"><strong>English</strong> | <a href="https://killercoda.com/kueue/scenario/05-workload-zh">中文</a></p>

Follow a four-GPU experiment from submission to completion. Prove it kept its identity during the wait in 20 minutes.

Prepare one eight-GPU A100 queue. You create the competing Jobs and simulate both exits.

**Lab** · Two real nodes run Kubernetes, KWOK and Kueue. Eight virtual nodes advertise 64 simulated GPUs. Pods on them run no containers.

```text
Job → Workload → QuotaReserved → Admitted
Job resumed → Pod → Finished
```
