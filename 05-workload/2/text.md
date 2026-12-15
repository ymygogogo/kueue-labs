QuotaReserved 表示预留，Admitted 表示检查通过。预期二者为 True，Job 解除挂起，记账 200m。

<details>
<summary>English</summary>

QuotaReserved records reservation. Admitted records clearance. Expect both true, suspension lifted and 200m accounted.

</details>

```
kubectl -n tenant-a get jobs,workloads.kueue.x-k8s.io,pods
kubectl describe clusterqueue tenant-a-cq
kubectl -n tenant-a describe workloads.kueue.x-k8s.io
```{{exec}}

### 验证与排查 / Check and troubleshoot

`lab check 2`{{exec}}

检查 lab inspect queues 的 Conditions 与 flavorsUsage。

<details>
<summary>English</summary>

Inspect conditions and flavorsUsage with lab inspect queues.

</details>
