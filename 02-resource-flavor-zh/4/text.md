## 为两种卡分别分配额度

A100 排在前，H100 排在后。各分配 16 卡，再接入 default 队列。

```
kubectl apply -f /opt/kueue-labs/resources/team-a-dual.yaml
kubectl apply -f /opt/kueue-labs/resources/team-a-localqueue.yaml
lab check 4
lab quota
lab queues
```{{exec}}

**预期结果**

> 同一队列显示两行，各有 16 卡配额，已用 0。

同一个 ClusterQueue 为不同 Flavor 分别记账。

**排查建议**

检查 tenant-a-cq 的 Active 条件。

---

查看完整清单（可选）

**ClusterQueue ·  tenant-a-cq**

`cat /opt/kueue-labs/resources/team-a-dual.yaml`{{exec}}

**LocalQueue · tenant-a default**

`cat /opt/kueue-labs/resources/team-a-localqueue.yaml`{{exec}}
