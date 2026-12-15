恢复租户标签，预期原 probe 获准，不用删除任务。

<details>
<summary>English</summary>

Restore the tenant label. Expect the original probe to be admitted without deletion.

</details>

```
kubectl label ns tenant-b labs.kueue.dev/tenant=tenant-b --overwrite
kubectl get workloads.kueue.x-k8s.io -A
```{{exec}}

### 验证与排查 / Check and troubleshoot

`lab check 4`{{exec}}

检查 lab inspect queues 的 Conditions 与 flavorsUsage。

<details>
<summary>English</summary>

Inspect conditions and flavorsUsage with lab inspect queues.

</details>
