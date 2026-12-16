## 只修复标签，保留原任务

恢复 B 的标签，核对等待任务的 UID 及两队的用量变化。

```
kubectl label ns tenant-b labs.kueue.dev/tenant=tenant-b --overwrite
lab check 8
lab trace train-b-02 -n tenant-b
lab jobs
```{{exec}}

**预期结果**

> 原任务在 H100 启动。B 占 5/8，A 仍占 4/8。

命名空间重新匹配后，Kueue 可以准入原来等待的请求。

**排查建议**

核对原 UID 和实时标签。
