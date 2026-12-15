Select virtual A100 nodes. nodeLabels constrain placement after admission and nodeTaints let Kueue check tolerations early. The flavor alone allocates no quota.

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

**Expected result**

> gpu-a100 → NVIDIA-A100 · 4 matching nodes

**Troubleshooting**

Check name and nodeLabels.

`lab check 3`{{exec}}
