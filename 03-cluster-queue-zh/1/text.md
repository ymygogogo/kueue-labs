## 建立八卡预算

团队预算是 8 张 A100。在同一个资源组里找到 GPU、CPU 和内存各自的 nominalQuota。

`coveredResources` 列出共同核算的资源。在 gpu-a100 下按名称逐一查 nominalQuota，不能从节点库存反推额度。

**动手操作**

```
kubectl apply -f /opt/kueue-labs/resources/team-a-clusterqueue.yaml
```{{exec}}

**用 kubectl 观察**

```
kubectl get clusterqueues.kueue.x-k8s.io tenant-a-cq -o json | jq .spec.resourceGroups
kubectl describe clusterqueue.kueue.x-k8s.io tenant-a-cq
```{{exec}}

**预期结果**

> 队列已激活，额度为 8 GPU、128 CPU、1 TiB 内存。

coveredResources 声明共同核算的资源，每种资源在该 Flavor 下都有独立额度。

**用 lab 对照 · 只读**

`lab quota` · 按 CQ、Flavor 和 nvidia.com/gpu 名称对齐。QUOTA 取 nominalQuota，RESERVED 和 USED 分别取 status.flavorsReservation 和 flavorsUsage 中的 total。FREE = QUOTA − RESERVED，N/A 表示尚未报告。

```
lab quota
```{{exec}}

**验证**

```
lab check 1
```{{exec}}

**排查建议**

检查 gpu-a100 和 Active 条件。

---

查看完整清单（可选）

**ClusterQueue ·  tenant-a-cq**

`cat /opt/kueue-labs/resources/team-a-clusterqueue.yaml`{{exec}}
