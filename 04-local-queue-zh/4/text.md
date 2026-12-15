只恢复标签，无需重新提交。原 test-b 应在 H100 上启动，B 使用 9 卡，A 仍占 8 卡。

```
kubectl label ns tenant-b labs.kueue.dev/tenant=tenant-b --overwrite
lab jobs
lab status
```{{exec}}

**预期结果**

> test-b 进入运行状态，A 占 8 卡，B 占 9 卡。

**排查建议**

若仍未恢复，检查 Workload 事件及 LocalQueue 状态。

`lab check 4`{{exec}}
