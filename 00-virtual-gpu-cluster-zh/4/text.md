删除大 Pod 后，调度器因资源释放而重试。原来的 extra 应绑定到 gpu-a100-01，该节点剩 7 卡。

```
kubectl delete pod full --ignore-not-found
kubectl wait pod/extra --for=condition=Ready --timeout=90s
lab gpu
```{{exec}}

**预期结果**

> extra 变为 Running，gpu-a100-01 空闲 7 卡。

**排查建议**

检查 full 是否仍在终止，并查看近期事件。

`lab check 4`{{exec}}
