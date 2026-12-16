## 按型号盘点

找出 nvidia.com/gpu.product。单台机器最多容纳几卡？

```
lab nodes
lab gpu
```{{exec}}

**预期结果**

> 两种型号各四台，单机 8 卡。

两种节点声明相同的扩展资源名，产品标签区分型号。

**排查建议**

节点缺失时检查 lab inspect kwok。

`lab check 1`{{exec}}
