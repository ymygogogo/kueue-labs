写入结束标记让进程正常退出。预期 Job Complete、Workload Finished、预留及使用归零。

<details>
<summary>English</summary>

Signal a clean exit. Expect Job Complete, Workload Finished and zero reserved and used quota.

</details>

```
kubectl -n tenant-a exec job/training -- touch /tmp/done
kubectl -n tenant-a wait --for=condition=complete job/training --timeout=90s
kubectl -n tenant-a get jobs,workloads.kueue.x-k8s.io,pods
kubectl describe clusterqueue tenant-a-cq
```{{exec}}

### 验证与排查 / Check and troubleshoot

`lab check 4`{{exec}}

检查 lab inspect queues 的 Conditions 与 flavorsUsage。

<details>
<summary>English</summary>

Inspect conditions and flavorsUsage with lab inspect queues.

</details>
