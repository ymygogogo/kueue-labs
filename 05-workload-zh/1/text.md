## 确认初始额度

实验开始前，队列能预留几张卡？

```
lab queues
lab quota
```{{exec}}

**预期结果**

> tenant-a-cq 有 8 张 A100 额度。

default 把本命名空间的请求送入团队队列。

**排查建议**

检查两级队列的 Active 条件。

`lab check 1`{{exec}}
