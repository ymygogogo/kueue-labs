## B 也使用同名入口

在 tenant-b 也使用 default，令 spec.clusterQueue 指向 tenant-b-cq。

```
kubectl apply -f /opt/kueue-labs/resources/team-b-localqueue.yaml
lab check 3
lab queues
```{{exec}}

**预期结果**

> 两个 default 都处于激活状态，分别指向各自的集群队列。

Job 所属命名空间决定同名标签指向的入口。

**排查建议**

分别在两个命名空间 describe default。

---

查看完整清单（可选）

**LocalQueue · tenant-b default**

`cat /opt/kueue-labs/resources/team-b-localqueue.yaml`{{exec}}
