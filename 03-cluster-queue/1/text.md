## Create an eight-GPU pool

The team owns eight A100 cards in the budget. Read nominalQuota for GPU, CPU and memory in the same resource group.

```
kubectl apply -f /opt/kueue-labs/resources/team-a-clusterqueue.yaml
lab check 1
lab quota
kubectl get clusterqueue tenant-a-cq -o json | jq .spec.resourceGroups
```{{exec}}

**Expected result**

> Active queue · 8 GPUs · 128 CPU · 1 TiB memory.

coveredResources lists what Kueue accounts for together. Each resource has its own limit in this flavor.

**Troubleshooting**

Check gpu-a100 and Active conditions.

---

View full manifests (optional)

**ClusterQueue ·  tenant-a-cq**

`cat /opt/kueue-labs/resources/team-a-clusterqueue.yaml`{{exec}}
