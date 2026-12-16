## 先分清集群余量和团队额度

A、B 共用硬件。先看 lab gpu 最后一行的 TOTAL，再数 A100 节点。对照 lab quota 的 QUOTA 和 USED。

```
lab gpu
lab quota
lab queues
```{{exec}}

**预期结果**

> 共 64 卡，其中 A100 有 32 卡。两队各用 0/8。

lab gpu 的 FREE 按节点扣除已绑定请求，lab quota 的 FREE 按队列扣除预留。两队没有加入共享组。

**排查建议**

检查两个队列的 Flavor 都为 gpu-a100，且各自有已激活的 default 入口。

`lab check 1`{{exec}}
