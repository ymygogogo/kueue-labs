用 nodeLabels 选择虚拟 A100 节点，nodeTaints 描述调度约束。预期只新增资源分类，后续由队列提供配额，创建 Flavor 本身不会启动 Pod。

**排查建议**

核对名称与 nodeLabels。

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

`lab check 3`{{exec}}
