## 接通提交入口

连接 tenant-a/default。多一个提交入口会增加配额吗？

```
kubectl apply -f /opt/kueue-labs/resources/team-a-localqueue.yaml
lab check 2
lab queues
lab quota
```{{exec}}

**预期结果**

> 配额仍为 8，预留为 0。

LocalQueue 只负责路由，预算保存在 ClusterQueue。

**排查建议**

检查 spec.clusterQueue 是否为 tenant-a-cq。

---

查看完整清单（可选）

**LocalQueue · tenant-a default**

`cat /opt/kueue-labs/resources/team-a-localqueue.yaml`{{exec}}
