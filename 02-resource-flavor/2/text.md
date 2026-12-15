nodeLabels defines the selector to inject. Expect gpu-a100 to reference a100.

**Troubleshooting**

Check label spelling.

**gpu**

```yaml
apiVersion: kueue.x-k8s.io/v1beta2
kind: ResourceFlavor
metadata:
  name: gpu-a100
spec:
  nodeLabels:
    labs.kueue.dev/accelerator: a100
```

```
kubectl apply -f /opt/kueue-labs/resources/gpu.yaml
kubectl get resourceflavor gpu-a100 -o yaml
```{{exec}}

`lab check 2`{{exec}}
