## 找到真实控制器

对照 lab nodes 和 Pod 的 NODE 列。哪台机器真正运行控制器？

```
lab nodes
kubectl get pods -n kueue-system -o wide
kubectl get pods -n kube-system -l app=kwok-controller -o wide
kubectl get deploy kwok-controller -n kube-system -o wide
```{{exec}}

**预期结果**

> 真实 Worker 承载两个控制器，另有 8 台模拟 GPU 节点。

Deployment 将控制器固定在真实节点。KWOK 更新虚拟 Pod 状态，容器镜像不会执行。

**排查建议**

用 lab inspect controller 和 lab inspect kwok 检查选择器。

`lab check 1`{{exec}}
