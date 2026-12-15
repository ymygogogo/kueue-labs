<details name="language">
<summary>简体中文</summary>

恢复租户标签，预期原 probe 获准，不用删除任务。

**排查建议**

检查 lab inspect queues 的 Conditions 与 flavorsUsage。

</details>

<details name="language" open>
<summary>English</summary>

Restore the tenant label. Expect the original probe to be admitted without deletion.

**Troubleshooting**

Inspect conditions and flavorsUsage with lab inspect queues.

</details>


```
kubectl label ns tenant-b labs.kueue.dev/tenant=tenant-b --overwrite
kubectl get workloads.kueue.x-k8s.io -A
```{{exec}}

`lab check 4`{{exec}}
