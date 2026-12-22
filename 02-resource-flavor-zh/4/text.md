## 为两种卡分别分配额度

A100 排在前，H100 排在后。各分配 16 卡，再接入 default 队列。

**动手操作**

```
kubectl apply -f /opt/kueue-labs/resources/team-a-dual.yaml
kubectl apply -f /opt/kueue-labs/resources/team-a-localqueue.yaml
```{{exec}}

**从命名空间找到队列入口**

```
kubectl get localqueues.kueue.x-k8s.io -A -o wide
```{{exec}}

**用 kubectl 观察**

```
kubectl describe clusterqueue.kueue.x-k8s.io tenant-a-cq
```{{exec}}

**预期结果**

> 同一队列显示两行，各有 16 卡配额，已用 0。

同一个 ClusterQueue 为不同 Flavor 分别记账。

**用 lab 对照 · 只读**

`lab quota` · 按 CQ、Flavor 和 nvidia.com/gpu 名称对齐。QUOTA 取 nominalQuota，RESERVED 和 USED 分别取 status.flavorsReservation 和 flavorsUsage 中的 total。FREE = QUOTA − RESERVED，N/A 表示尚未报告。

`lab queues` · 同时列出两级队列。用命名空间和名称定位入口，沿 spec.clusterQueue 找预算。计数列的单位是 Workload，卡数要查资源明细。

```
lab quota
lab queues
```{{exec}}

**验证**

```
lab check 4
```{{exec}}

**排查建议**

检查 tenant-a-cq 的 Active 条件。

---

查看完整清单（可选）

**ClusterQueue ·  tenant-a-cq**

`cat /opt/kueue-labs/resources/team-a-dual.yaml`{{exec}}

**LocalQueue · tenant-a default**

`cat /opt/kueue-labs/resources/team-a-localqueue.yaml`{{exec}}
