调度器选中一台 A100 节点。action 标签为 hold 时，KWOK 维持 Running。这里没有实际训练进程或容器日志。

```
kubectl describe pods -n tenant-a -l job-name=train
lab gpu
```{{exec}}

**预期结果**

> PodScheduled=True，运行在一台 gpu-a100-0x 节点上。

**排查建议**

查看 PodScheduled，用 lab nodes 对照实际绑定节点。

`lab check 3`{{exec}}
