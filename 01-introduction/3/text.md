Select virtual A100 nodes with nodeLabels. nodeTaints describes the scheduling constraint. Expect a new flavor with no Pod or quota until a queue uses it.

**Troubleshooting**

Check name and nodeLabels.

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
