## 确认实际落点

四卡实验最终落在哪台虚拟节点？

```
lab check 9
lab trace train-a-02 -n tenant-a
lab gpu
```{{exec}}

**预期结果**

> 原 Job 的 Pod 在 A100 节点上显示 Running。

节点名证明完成了绑定。Running 由 KWOK 模拟，不执行训练代码。

**排查建议**

若 Pod 为 Pending，检查 PodScheduled 和事件。
