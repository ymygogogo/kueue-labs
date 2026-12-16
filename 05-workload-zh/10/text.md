## 核对两份用量

结束实验，对比节点请求和队列账单。

```
lab job complete train-a-02 -n tenant-a
lab check 10
lab summary
```{{exec}}

**预期结果**

> 两个任务都已完成，USED 与 RESERVED 归零，64 张模拟卡全部空闲。

已完成的 Workload 可保留供审计，同时释放配额。

**排查建议**

用 lab jobs 排查其他活跃任务。
