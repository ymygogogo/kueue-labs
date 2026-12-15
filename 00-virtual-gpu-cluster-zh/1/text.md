两个可用区、四个机架里各有一组节点，全局共 4 台 A100 和 4 台 H100，每台声明 8 卡。KWOK 根据注解接管虚拟节点，通过 Stage 更新状态。NoSchedule 污点隔离普通 Pod，宽泛容忍污点的系统 DaemonSet 仍可能出现。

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

**预期结果**

> 8 台节点各 8 卡，共 64 卡。每种型号各占 32 卡。

**排查建议**

若节点一直未就绪，用 lab inspect kwok 和 lab inspect stages 查看接管范围和规则。

`lab check 1`{{exec}}
