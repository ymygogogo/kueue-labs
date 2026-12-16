## Let Kueue choose

Submit another two-GPU Job without the product selector. Both flavors have capacity.

```
kubectl apply -f /opt/kueue-labs/resources/train-auto.yaml
lab check 6
lab trace train-auto -n tenant-a
lab jobs
```{{exec}}

**Expected result**

> gpu-a100 is assigned. A100 usage rises to 4, H100 stays at 2.

With both flavors available and this queue policy, the first fitting flavor wins.

**Troubleshooting**

Inspect resourceGroups order on the ClusterQueue.

---

View full manifests (optional)

**Job · tenant-a train-auto**

`cat /opt/kueue-labs/resources/train-auto.yaml`{{exec}}
