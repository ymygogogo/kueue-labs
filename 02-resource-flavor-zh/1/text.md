产品标签区分两种池。每种型号共 32 卡，单机上限 8 卡。调度器根据可分配量和已有请求判断余量。

```
lab nodes
lab gpu
```{{exec}}

**预期结果**

> A100 和 H100 各 4 台，单机 8 卡。

**排查建议**

用 kubectl describe node gpu-h100-01 检查单机可分配量。

`lab check 1`{{exec}}
