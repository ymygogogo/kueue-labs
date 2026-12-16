## 只结束 A 的第一个任务

只让 train-a-01 模拟成功退出。不要修改两个四卡任务。

```
lab job complete train-a-01 -n tenant-a
lab check 5
kubectl get job,workload -n tenant-a
```{{exec}}

**预期结果**

> train-a-01 已完成，对应 Workload 的 Finished=True。

KWOK 上报 Pod 成功，Job 控制器记录完成，Kueue 可以立刻重新分配额度。

**排查建议**

用 lab inspect stages 查看 pod-complete 规则。
