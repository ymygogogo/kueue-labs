#!/usr/bin/env bash
set -euo pipefail
dest=${1:?output directory}
mkdir -p "$dest"
for model in a100 h100; do
  for i in 1 2 3 4; do
    name=gpu-$model-0$i
    zone=a; rack=1
    if ((i>2)); then zone=b; rack=3; fi
    if [[ $model == h100 ]]; then rack=$((rack+1)); fi
    cat > "$dest/$name.yaml" <<NODE
apiVersion: v1
kind: Node
metadata:
  name: $name
  annotations:
    kwok.x-k8s.io/node: fake
  labels:
    kubernetes.io/hostname: $name
    kubernetes.io/os: linux
    kubernetes.io/arch: amd64
    nvidia.com/gpu.product: NVIDIA-${model^^}
    nvidia.com/gpu.count: "8"
    topology.kubernetes.io/zone: zone-$zone
    labs.kueue.dev/rack: rack-0$rack
    labs.kueue.dev/node-type: virtual-gpu
    labs.kueue.dev/managed-by: kueue-labs
spec:
  taints:
    - {key: kwok.x-k8s.io/node, value: fake, effect: NoSchedule}
status:
  capacity: &capacity
    cpu: "128"
    memory: 1Ti
    pods: "110"
    nvidia.com/gpu: "8"
  allocatable: *capacity
NODE
  done
done
