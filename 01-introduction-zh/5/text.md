## 没有默认队列时会怎样？

向 B 提交未写队列标签的四卡 Job。按 UID 查找对应的 Pod 和 Workload。

```
kubectl apply -f /opt/kueue-labs/resources/train-plain.yaml
lab check 5
lab trace train-plain -n tenant-b
kubectl get workloads -n tenant-b
```{{exec}}

**预期结果**

> Pod 为 Running，没有对应 Workload 和队列，A 用量为 0。

当前配置下 B 的任务未被 Kueue 管理，仍会占用节点上的 4 卡。

**排查建议**

检查 B 是否意外创建了 default 队列，或 Job 是否带队列标签。

---

查看完整清单（可选）

**Job · tenant-b train-plain**

`cat /opt/kueue-labs/resources/train-plain.yaml`{{exec}}
