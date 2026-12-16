## 同样不写标签，换到 A 队

对照 train-default 与 train-plain。两个 Job 都未写队列标签，同样请求 4 卡。查看 A 中实际保存的标签。

```
kubectl apply -f /opt/kueue-labs/resources/train-default.yaml
lab check 7
kubectl get job train-default -n tenant-a --show-labels
lab trace train-default -n tenant-a
```{{exec}}

**预期结果**

> API 自动补上 queue-name=default。任务因 WaitingForQuota 暂停，没有 Pod。

此配置下名为 default 的 LocalQueue 触发自动分配。迁移到其他集群时要核实版本和控制策略。

**排查建议**

对照提交清单和 kubectl get job train-default -n tenant-a -o yaml。

---

查看完整清单（可选）

**Job · tenant-a train-default**

`cat /opt/kueue-labs/resources/train-default.yaml`{{exec}}
