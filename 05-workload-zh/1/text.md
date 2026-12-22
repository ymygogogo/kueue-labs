## 确认初始额度

实验开始前，队列能预留几张卡？

**从命名空间找到队列入口**

```
kubectl get localqueues.kueue.x-k8s.io -A -o wide
```{{exec}}

**用 kubectl 观察**

```
kubectl describe clusterqueue.kueue.x-k8s.io tenant-a-cq
```{{exec}}

**预期结果**

> tenant-a-cq 有 8 张 A100 额度。

default 把本命名空间的请求送入团队队列。

**用 lab 对照 · 只读**

`lab queues` · 同时列出两级队列。用命名空间和名称定位入口，沿 spec.clusterQueue 找预算。计数列的单位是 Workload，卡数要查资源明细。

`lab quota` · 按 CQ、Flavor 和 nvidia.com/gpu 名称对齐。QUOTA 取 nominalQuota，RESERVED 和 USED 分别取 status.flavorsReservation 和 flavorsUsage 中的 total。FREE = QUOTA − RESERVED，N/A 表示尚未报告。

```
lab queues
lab quota
```{{exec}}

**验证**

```
lab check 1
```{{exec}}

**排查建议**

检查两级队列的 Active 条件。
