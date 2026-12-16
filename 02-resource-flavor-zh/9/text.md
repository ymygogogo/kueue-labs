## 对照单机九卡请求

A100 配额还剩 10 卡。让单个 Pod 申请 9 卡，对照 ADMITTED 和 Pod 事件。

```
kubectl apply -f /opt/kueue-labs/resources/train-large.yaml
lab check 9
lab trace train-large -n tenant-a
kubectl describe pods -n tenant-a -l job-name=train-large | tail -6
lab gpu
```{{exec}}

**预期结果**

> 已准入，Pod 却处于 Pending，原因 Insufficient nvidia.com/gpu。准入 17 卡，绑定 8 卡。

队列额度充足，单个 Pod 无法跨节点拼卡。这次已经有可供排查的 Pod。

**排查建议**

检查 PodScheduled，将单机可分配量与请求量对照。

---

查看完整清单（可选）

**Job · tenant-a train-large**

`cat /opt/kueue-labs/resources/train-large.yaml`{{exec}}
