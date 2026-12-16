## 同样申请 4 卡，换成 B 队

换到 B 队的 default 入口提交相同请求。A 队更早提交的任务会挡住它吗？

```
kubectl apply -f /opt/kueue-labs/resources/train-b-01.yaml
lab check 4
lab jobs
lab quota
lab workloads
```{{exec}}

**预期结果**

> A 的第二个任务仍为 Queued，B 的任务 Running，使用 4/8。

两个 ClusterQueue 独立核算。两队使用相同型号，结果差异来自各自剩余的预算。

**排查建议**

运行 lab queues 核对两个 default 分别指向哪个 ClusterQueue。

---

查看完整清单（可选）

**Job · tenant-b train-b-01**

`cat /opt/kueue-labs/resources/train-b-01.yaml`{{exec}}
