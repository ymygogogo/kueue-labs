## Describe A100

Map gpu-a100 to the NVIDIA-A100 product label and the virtual node type.

```
kubectl apply -f /opt/kueue-labs/resources/gpu-a100.yaml
lab check 2
kubectl get resourceflavor gpu-a100 -o json | jq .spec
```{{exec}}

**Expected result**

> nodeLabels selects NVIDIA-A100.

nodeTaints lets Kueue consider the toleration before admission.

**Troubleshooting**

Compare keys with gpu-a100-01 labels.

---

View full manifests (optional)

**ResourceFlavor ·  gpu-a100**

`cat /opt/kueue-labs/resources/gpu-a100.yaml`{{exec}}
