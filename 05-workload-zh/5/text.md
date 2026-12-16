## 查看预留失败原因

哪条条件说明实验为什么要等？

```
lab workloads
lab quota
kubectl get events -n tenant-a --sort-by=.metadata.creationTimestamp
```{{exec}}

**预期结果**

> QuotaReserved 为 False。等待的四卡申请没有让 USED 超过 8。

Conditions 反映当前状态，事件可能过期或合并。

**排查建议**

执行 kubectl describe workload -n tenant-a 查看条件。

`lab check 5`{{exec}}
