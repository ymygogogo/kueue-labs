将运行中 Pod 的 action 标签从 hold 改成 complete。KWOK Stage 上报成功，Job 控制器标记 Complete，Kueue 归还全部 8 卡。用这种模拟退出方式测试策略。

```
lab job complete train -n tenant-a
kubectl wait -n tenant-a job/train --for=condition=Complete --timeout=90s
lab gpu
lab status
```{{exec}}

**预期结果**

> train 为 Complete，队列用量归零，FREE 恢复到 64。

**排查建议**

确认 Running 后再执行。若没有结束，用 lab inspect stages 核对规则。

`lab check 6`{{exec}}
