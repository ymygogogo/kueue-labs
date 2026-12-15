<p align="center"><strong>English</strong> | <a href="https://killercoda.com/ymygogogo/scenario/00-virtual-gpu-cluster-zh">中文</a></p>

Can a team test a 64-GPU platform on two machines? In 25 minutes, observe real scheduling decisions and simulated Pod transitions.

Install KWOK, its Stages, virtual nodes and Kueue. Create the queues yourself after testing raw Pods.

**Lab** · Two real nodes run Kubernetes, KWOK and Kueue. Eight virtual nodes advertise 64 simulated GPUs. Pods on them run no containers.

```text
Node Ready → PodScheduled → KWOK Running
```
