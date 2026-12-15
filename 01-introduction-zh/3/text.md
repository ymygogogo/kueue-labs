选择虚拟 A100 节点。nodeLabels 会约束准入后的节点选择，nodeTaints 让 Kueue 提前检查容忍条件。此时还没有划分配额。

**a100**

```yaml
apiVersion: kueue.x-k8s.io/v1beta2
kind: ResourceFlavor
metadata:
  name: gpu-a100
spec:
  nodeLabels:
    labs.kueue.dev/node-type: virtual-gpu
    nvidia.com/gpu.product: NVIDIA-A100
  nodeTaints:
    - key: kwok.x-k8s.io/node
      value: fake
      effect: NoSchedule
```

```
kubectl apply -f /opt/kueue-labs/resources/a100.yaml
kubectl get resourceflavor gpu-a100 -o yaml
lab nodes
```{{exec}}

**预期结果**

> gpu-a100 匹配 NVIDIA-A100，共 4 台节点。

**排查建议**

核对名称与 nodeLabels。

`lab check 3`{{exec}}
