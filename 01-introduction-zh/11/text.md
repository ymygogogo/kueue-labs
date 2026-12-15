结束 four，对照队列用量与节点请求量。任务归还配额后，仍然可以查看已完成的 Job 记录。

```
lab job complete four -n tenant-a
kubectl wait -n tenant-a job/four --for=condition=Complete --timeout=90s
kubectl get jobs,workloads -n tenant-a
kubectl describe clusterqueue tenant-a-cq
lab gpu
```{{exec}}

**预期结果**

> 两个 Job 均为 Complete，GPU 预留量为 0，集群空闲 64 卡。

**排查建议**

检查两个 Workload 的 Finished，等待队列控制器更新计数。

`lab check 11`{{exec}}
