写入结束标记让进程正常退出。预期 Job Complete、Workload Finished、预留及使用归零。

**排查建议**

检查 lab inspect queues 的 Conditions 与 flavorsUsage。

```
kubectl -n tenant-a exec job/training -- touch /tmp/done
kubectl -n tenant-a wait --for=condition=complete job/training --timeout=90s
kubectl -n tenant-a get jobs,workloads.kueue.x-k8s.io,pods
kubectl describe clusterqueue tenant-a-cq
```{{exec}}

`lab check 4`{{exec}}
