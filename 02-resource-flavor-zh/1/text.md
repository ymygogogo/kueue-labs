产品标签区分两种池。每种型号共 32 卡，单机上限 8 卡。调度器根据可分配量和已有请求判断余量。

**排查建议**

用 kubectl describe node gpu-h100-01 检查单机可分配量。

```
lab nodes
lab gpu
```{{exec}}

`lab check 1`{{exec}}
