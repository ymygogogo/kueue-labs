Both flavors select virtual nodes with different product labels. nodeTaints lets Kueue evaluate tolerations before admission. Expect two ResourceFlavors.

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

**Expected result**

> gpu-a100 and gpu-h100 share a taint and select different products.

**Troubleshooting**

Compare the exact spelling of NVIDIA-A100 and NVIDIA-H100 with node labels.

`lab check 2`{{exec}}
