## Describe A100

Map gpu-a100 to the NVIDIA-A100 product label and the virtual node type.

A Flavor name is a queue reference. `nodeLabels` matches a node product. `nodeTaints` tells Kueue which tolerations matter. A toleration alone never selects a model.

**Apply the change**

```
kubectl apply -f /opt/kueue-labs/resources/gpu-a100.yaml
```{{exec}}

**Inspect with kubectl**

```
kubectl get resourceflavor gpu-a100 -o json | jq .spec
```{{exec}}

**Expected result**

> nodeLabels selects NVIDIA-A100.

nodeTaints lets Kueue consider the toleration before admission.

**Verify**

```
lab check 2
```{{exec}}

**Troubleshooting**

Compare keys with gpu-a100-01 labels.

---

View full manifests (optional)

**ResourceFlavor ·  gpu-a100**

`cat /opt/kueue-labs/resources/gpu-a100.yaml`{{exec}}
