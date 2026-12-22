## 先分清集群余量和团队额度

A、B 共用节点。A 可以用掉 B 的空闲额度吗？先查入口，再数卡。

`-A` 跨命名空间查询，省略时只看当前命名空间。这里的 `default` 是 LocalQueue（LQ）的名称。沿 CLUSTERQUEUE 列找到集群级预算（CQ）。`-o wide` 增加显示列，不会把任务数换算成卡数。

**从命名空间找到队列入口**

```
kubectl get localqueues.kueue.x-k8s.io -A -o wide
```{{exec}}

**核对 GPU 预留和准入量**

```
kubectl describe clusterqueue.kueue.x-k8s.io tenant-a-cq
```{{exec}}

**用 kubectl 观察**

```
kubectl get nodes \
  -o custom-columns='NODE:.metadata.name,GPU:.status.allocatable.nvidia\.com/gpu,MODEL:.metadata.labels.nvidia\.com/gpu\.product'
kubectl get pods -A -l batch.kubernetes.io/job-name -o wide
```{{exec}}

**预期结果**

> 共 64 卡，其中 A100 有 32 卡。两队各用 0/8。

应看到 `tenant-a/default → tenant-a-cq` 和 `tenant-b/default → tenant-b-cq`。在 describe 中沿 gpu-a100 → Resources → nvidia.com/gpu 读取 Nominal Quota 与两组 Total。最后一条查询列出带 Job 标签的 Pod，初始为空。

输出节选

```text
NAMESPACE  NAME     CLUSTERQUEUE
tenant-a   default  tenant-a-cq
tenant-b   default  tenant-b-cq
```

**用 lab 对照 · 只读**

`lab gpu` · 按虚拟节点统计。TOTAL 取 allocatable，REQUESTED 汇总已绑定且未结束的 Pod 普通容器 GPU 请求。FREE 是两者之差，无法衡量 GPU 实际利用率。

`lab quota` · 按 CQ、Flavor 和 nvidia.com/gpu 名称对齐。QUOTA 取 nominalQuota，RESERVED 和 USED 分别取 status.flavorsReservation 和 flavorsUsage 中的 total。FREE = QUOTA − RESERVED，N/A 表示尚未报告。

`lab queues` · 同时列出两级队列。用命名空间和名称定位入口，沿 spec.clusterQueue 找预算。计数列的单位是 Workload，卡数要查资源明细。

```
lab gpu
lab quota
lab queues
```{{exec}}

**验证**

```
lab check 1
```{{exec}}

**排查建议**

检查两个队列的 Flavor 都为 gpu-a100，且各自有已激活的 default 入口。
