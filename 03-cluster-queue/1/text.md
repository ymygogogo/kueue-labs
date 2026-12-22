## Create an eight-GPU pool

The team owns eight A100 cards in the budget. Read nominalQuota for GPU, CPU and memory in the same resource group.

`coveredResources` lists the resources accounted together. Match each name to its own nominalQuota under gpu-a100. The node inventory is independent of this budget.

**Apply the change**

```
kubectl apply -f /opt/kueue-labs/resources/team-a-clusterqueue.yaml
```{{exec}}

**Inspect with kubectl**

```
kubectl get clusterqueues.kueue.x-k8s.io tenant-a-cq -o json | jq .spec.resourceGroups
kubectl describe clusterqueue.kueue.x-k8s.io tenant-a-cq
```{{exec}}

**Expected result**

> Active queue · 8 GPUs · 128 CPU · 1 TiB memory.

coveredResources lists what Kueue accounts for together. Each resource has its own limit in this flavor.

**Compare with lab · read only**

`lab quota` · Per CQ and Flavor, match nvidia.com/gpu by name. QUOTA = nominalQuota. RESERVED and USED are totals from status.flavorsReservation and flavorsUsage. FREE = QUOTA − RESERVED. N/A means unreported.

```
lab quota
```{{exec}}

**Verify**

```
lab check 1
```{{exec}}

**Troubleshooting**

Check gpu-a100 and Active conditions.

---

View full manifests (optional)

**ClusterQueue ·  tenant-a-cq**

`cat /opt/kueue-labs/resources/team-a-clusterqueue.yaml`{{exec}}
