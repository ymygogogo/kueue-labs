Expect four A100 and four H100 nodes across two zones and four racks. Each advertises 8 GPUs. KWOK watches annotated nodes and writes status using Stages. A NoSchedule taint keeps ordinary Pods away. System DaemonSets with broad tolerations may still appear.

```yaml
apiVersion: v1
kind: Node
metadata:
  name: gpu-a100-01
  annotations:
    kwok.x-k8s.io/node: fake
  labels:
    kubernetes.io/hostname: gpu-a100-01
    kubernetes.io/os: linux
    kubernetes.io/arch: amd64
    nvidia.com/gpu.product: NVIDIA-A100
    nvidia.com/gpu.count: "8"
    topology.kubernetes.io/zone: zone-a
    labs.kueue.dev/rack: rack-01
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
```

```
lab nodes
lab gpu
kubectl get stages.kwok.x-k8s.io
kubectl describe node gpu-a100-01
```{{exec}}

**Expected result**

> 8 nodes × 8 GPUs = 64. Each model contributes 32.

**Troubleshooting**

Check lab inspect kwok and lab inspect stages if a node stays NotReady.

`lab check 1`{{exec}}
