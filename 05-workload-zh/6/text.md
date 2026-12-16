## 模拟预训练结束

只让占满额度的 Pod 模拟成功退出，保留排队任务。

```
lab job complete train-a-01 -n tenant-a
lab check 6
kubectl get job,workload -n tenant-a
```{{exec}}

**预期结果**

> 第一个 Job 达到 Complete，关联 Workload 达到 Finished。

KWOK 更新 Pod 状态，Job 控制器与 Kueue 分别异步处理。

**排查建议**

查看首个 Pod 是否为 Succeeded。
