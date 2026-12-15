<details name="language">
<summary>简体中文</summary>

QuotaReserved 表示预留，Admitted 表示检查通过。预期二者为 True，Job 解除挂起，记账 200m。

**排查建议**

检查 lab inspect queues 的 Conditions 与 flavorsUsage。

</details>

<details name="language" open>
<summary>English</summary>

QuotaReserved records reservation. Admitted records clearance. Expect both true, suspension lifted and 200m accounted.

**Troubleshooting**

Inspect conditions and flavorsUsage with lab inspect queues.

</details>


```
kubectl -n tenant-a get jobs,workloads.kueue.x-k8s.io,pods
kubectl describe clusterqueue tenant-a-cq
kubectl -n tenant-a describe workloads.kueue.x-k8s.io
```{{exec}}

`lab check 2`{{exec}}
