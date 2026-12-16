## 建立八卡预算

团队预算是 8 张 A100。在同一个资源组里找到 GPU、CPU 和内存各自的 nominalQuota。

```
kubectl apply -f /opt/kueue-labs/resources/team-a-clusterqueue.yaml
lab check 1
lab quota
kubectl get clusterqueue tenant-a-cq -o json | jq .spec.resourceGroups
```{{exec}}

**预期结果**

> 队列已激活，额度为 8 GPU、128 CPU、1 TiB 内存。

coveredResources 声明共同核算的资源，每种资源在该 Flavor 下都有独立额度。

**排查建议**

检查 gpu-a100 和 Active 条件。

---

查看完整清单（可选）

**ClusterQueue ·  tenant-a-cq**

`cat /opt/kueue-labs/resources/team-a-clusterqueue.yaml`{{exec}}
