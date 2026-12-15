只触发 train 的模拟完成。KWOK Stage 上报成功，Job 控制器记录 Complete，Kueue 为 Workload 标记 Finished。释放的配额可以立即被使用，因此可能看不到用量归零的瞬间。

```
lab job complete train -n tenant-a
kubectl wait -n tenant-a job/train --for=condition=Complete --timeout=90s
kubectl get workloads -n tenant-a
```{{exec}}

**预期结果**

> train 变为 Complete，对应 Workload 的 Finished=True。

**排查建议**

先确认 train 此前为 Running，再用 lab inspect stages 查看 pod-complete 规则。

`lab check 9`{{exec}}
