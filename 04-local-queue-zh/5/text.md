## 模拟标签误改

将 B 的租户标签改为 blocked，保持队列与任务不变。检查已经运行的 Pod。

```
kubectl label ns tenant-b labs.kueue.dev/tenant=blocked --overwrite
lab check 5
kubectl get ns tenant-b --show-labels
lab jobs
```{{exec}}

**预期结果**

> 标签不再匹配，两个在运行的任务都继续执行。

在本实验中，改变标签不会取消已有准入。

**排查建议**

先核对原任务 UID，避免重建。
