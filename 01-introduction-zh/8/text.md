## 追踪恢复过程

释放 8 卡，观察等待任务的事件和 Pod 所在节点。

```
lab job complete train-a-01 -n tenant-a
lab check 8
lab trace train-default -n tenant-a
kubectl get events -n tenant-a --sort-by=.metadata.creationTimestamp | tail -12
```{{exec}}

**预期结果**

> 准入成功，暂停解除，Pod 为 Running，队列用量为 4。

Kueue 恢复 Job，Job 控制器创建 Pod，调度器执行绑定。事件可能过期，还要核对状态条件。

**排查建议**

用 kubectl describe workloads -n tenant-a 复核条件。
