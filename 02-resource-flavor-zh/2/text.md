两种 Flavor 都限定虚拟节点，产品标签各不相同。nodeTaints 让 Kueue 在准入前评估容忍条件。预期出现两个 ResourceFlavor。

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

**h100**

```yaml
apiVersion: kueue.x-k8s.io/v1beta2
kind: ResourceFlavor
metadata:
  name: gpu-h100
spec:
  nodeLabels:
    labs.kueue.dev/node-type: virtual-gpu
    nvidia.com/gpu.product: NVIDIA-H100
  nodeTaints:
    - key: kwok.x-k8s.io/node
      value: fake
      effect: NoSchedule
```

```
kubectl apply -f /opt/kueue-labs/resources/a100.yaml
kubectl apply -f /opt/kueue-labs/resources/h100.yaml
kubectl get resourceflavors -o yaml
```{{exec}}

**预期结果**

> 两个 Flavor 声明相同污点，产品标签不同。

**排查建议**

逐字对照节点上的 NVIDIA-A100 和 NVIDIA-H100 标签。

`lab check 2`{{exec}}
