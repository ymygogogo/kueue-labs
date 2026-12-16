## 只将 GPU 配额调高到十六

只把 GPU 的 nominalQuota 从 8 改到 16，保留两个原任务。

```
kubectl apply -f /opt/kueue-labs/resources/team-a-expanded.yaml
lab check 6
lab quota
lab jobs
lab trace train-a-02 -n tenant-a
```{{exec}}

**预期结果**

> 两个任务都在运行，已用 10，剩余 6，原任务 UID 不变。

队列更新后，Kueue 重新评估等待中的 Workload。

**排查建议**

检查当前 ClusterQueue 和第二个任务 UID。

---

查看完整清单（可选）

**ClusterQueue ·  tenant-a-cq**

`cat /opt/kueue-labs/resources/team-a-expanded.yaml`{{exec}}
