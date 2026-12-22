## 接通提交入口

连接 tenant-a/default。多一个提交入口会增加配额吗？

**动手操作**

```
kubectl apply -f /opt/kueue-labs/resources/team-a-localqueue.yaml
```{{exec}}

**用 kubectl 观察**

```
kubectl get localqueues.kueue.x-k8s.io -A -o wide
kubectl get clusterqueues.kueue.x-k8s.io -o json | jq -c '
  .items[] | .metadata.name as $cq |
  .status | {flavorsReservation,flavorsUsage} | to_entries[] |
  .key as $ledger | .value[]? | .name as $flavor |
  .resources[] | select(.name=="nvidia.com/gpu") |
  [$cq,$flavor,$ledger,.total]'
```{{exec}}

**预期结果**

> 配额仍为 8，预留为 0。

LocalQueue 只负责路由，预算保存在 ClusterQueue。

**用 lab 对照 · 只读**

`lab queues` · 同时列出两级队列。用命名空间和名称定位入口，沿 spec.clusterQueue 找预算。计数列的单位是 Workload，卡数要查资源明细。

`quota ← CQ status` 

```
lab queues
lab quota
```{{exec}}

**验证**

```
lab check 2
```{{exec}}

**排查建议**

检查 spec.clusterQueue 是否为 tenant-a-cq。

---

查看完整清单（可选）

**LocalQueue · tenant-a default**

`cat /opt/kueue-labs/resources/team-a-localqueue.yaml`{{exec}}
