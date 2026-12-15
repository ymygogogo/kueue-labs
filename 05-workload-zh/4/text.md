工具只给受管虚拟节点上归属该 Job 的运行中 Pod 加标签。预期 Pod Succeeded、Job Complete、Workload Finished，预留和准入用量均归零。

```
lab job complete train -n tenant-a
kubectl wait -n tenant-a job/train --for=condition=Complete --timeout=90s
lab jobs
lab status
```{{exec}}

**预期结果**

> Pod 成功退出，Job 为 Complete，Workload 为 Finished，用量归零。

**排查建议**

若未完成，检查 pod-complete Stage 和 Job 事件。

`lab check 4`{{exec}}
