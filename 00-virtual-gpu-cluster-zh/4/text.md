删除大 Pod 后，调度器因资源释放而重试。原来的 extra 应绑定到 gpu-a100-01，该节点剩 7 卡。

**排查建议**

检查 full 是否仍在终止，并查看近期事件。

```
kubectl delete pod full --ignore-not-found
kubectl wait pod/extra --for=condition=Ready --timeout=90s
lab gpu
```{{exec}}

`lab check 4`{{exec}}
