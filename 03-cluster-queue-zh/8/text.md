## 恢复八卡预算

用量已低于 8。恢复原清单，观察仍在运行的四卡任务。

```
kubectl apply -f /opt/kueue-labs/resources/team-a-clusterqueue.yaml
lab check 8
lab quota
lab jobs
```{{exec}}

**预期结果**

> 配额 8，已用 4，剩余 4。

现有请求在两种预算下都能容纳。这里验证的是缩容后仍高于当前用量的场景。

**排查建议**

缩容前确认 train-six 已完成。

---

查看完整清单（可选）

**ClusterQueue ·  tenant-a-cq**

`cat /opt/kueue-labs/resources/team-a-clusterqueue.yaml`{{exec}}
