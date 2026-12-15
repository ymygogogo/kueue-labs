QuotaReserved 表示预留配额，Admitted 允许 Job 恢复。随后调度器为创建出来的 Pod 选节点。请对照 admission 中的 Flavor 和 Pod 所在的节点。

```
kubectl describe workloads -n tenant-a
kubectl get pods -n tenant-a -o wide
lab gpu
```{{exec}}

**预期结果**

> QuotaReserved 和 Admitted 都为 True，train 为 Running，集群剩余 56 卡。

**排查建议**

Job 仍暂停就查 Workload。Pod 已创建却 Pending 就查 PodScheduled 和事件。

`lab check 7`{{exec}}
