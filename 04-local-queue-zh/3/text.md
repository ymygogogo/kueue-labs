## B 也使用同名入口

在 tenant-b 也使用 default，令 spec.clusterQueue 指向 tenant-b-cq。

**动手操作**

```
kubectl apply -f /opt/kueue-labs/resources/team-b-localqueue.yaml
```{{exec}}

**用 kubectl 观察**

```
kubectl get localqueues.kueue.x-k8s.io -A -o wide
```{{exec}}

**预期结果**

> 两个 default 都处于激活状态，分别指向各自的集群队列。

Job 所属命名空间决定同名标签指向的入口。

用命名空间和名称共同确定入口。先沿两个 `spec.clusterQueue` 找预算。LQ 统计实际用量，nominalQuota 配在 CQ。

**用 lab 对照 · 只读**

`lab queues` · 同时列出两级队列。用命名空间和名称定位入口，沿 spec.clusterQueue 找预算。计数列的单位是 Workload，卡数要查资源明细。

```
lab queues
```{{exec}}

**验证**

```
lab check 3
```{{exec}}

**排查建议**

分别在两个命名空间 describe default。

---

查看完整清单（可选）

**LocalQueue · tenant-b default**

`cat /opt/kueue-labs/resources/team-b-localqueue.yaml`{{exec}}
