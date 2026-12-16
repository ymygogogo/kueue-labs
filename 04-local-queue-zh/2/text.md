## 创建 A 的入口

在 tenant-a 创建 default。此时 B 的命名空间里也有它吗？

```
kubectl apply -f /opt/kueue-labs/resources/team-a-localqueue.yaml
lab check 2
kubectl get localqueues -A
```{{exec}}

**预期结果**

> 只有 tenant-a/default。

LocalQueue 是命名空间级资源。

**排查建议**

检查 metadata.namespace。

---

查看完整清单（可选）

**LocalQueue · tenant-a default**

`cat /opt/kueue-labs/resources/team-a-localqueue.yaml`{{exec}}
