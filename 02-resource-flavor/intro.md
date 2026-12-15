<p align="center"><strong>English</strong> | <a href="https://killercoda.com/ymygogogo/scenario/02-resource-flavor-zh">中文</a></p>

An admitted training Job never starts. Compare two GPU models, find the node limit and correct the request in 20 minutes.

Prepare tenant-a. Define both flavors and their quotas during the exercise.

**Lab** · Two real nodes run Kubernetes, KWOK and Kueue. Eight virtual nodes advertise 64 simulated GPUs. Pods on them run no containers.

```text
nodeLabels → Flavor → admission
Pod → node capacity → binding
```
