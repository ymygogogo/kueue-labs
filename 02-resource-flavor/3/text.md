## Describe H100

Change the product while keeping the same taint.

**Apply the change**

```
kubectl apply -f /opt/kueue-labs/resources/gpu-h100.yaml
```{{exec}}

**Inspect with kubectl**

```
kubectl get resourceflavor gpu-h100 -o json | jq .spec
```{{exec}}

**Expected result**

> The second flavor selects NVIDIA-H100.

A flavor describes constraints. Neither object grants quota yet.

**Verify**

```
lab check 3
```{{exec}}

**Troubleshooting**

Check case and spelling of NVIDIA-H100.

---

View full manifests (optional)

**ResourceFlavor ·  gpu-h100**

`cat /opt/kueue-labs/resources/gpu-h100.yaml`{{exec}}
