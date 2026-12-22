## 找到真实控制器

将 Pod 的 NODE 列与节点名对照。两个控制器实际运行在哪台 Worker 上？

**用 kubectl 观察**

```
kubectl get nodes \
  -o custom-columns='NODE:.metadata.name,GPU:.status.allocatable.nvidia\.com/gpu,MODEL:.metadata.labels.nvidia\.com/gpu\.product'
kubectl get pods -n kueue-system -o wide
kubectl get pods -n kube-system -l app=kwok-controller -o wide
kubectl get deploy kwok-controller -n kube-system -o wide
```{{exec}}

**预期结果**

> 真实 Worker 承载两个控制器，另有 8 台模拟 GPU 节点。

Deployment 将控制器固定在真实节点。KWOK 更新虚拟 Pod 状态，容器镜像不会执行。

**用 lab 对照 · 只读**

`lab nodes` · 读取 Node 名称、型号、区域和机架标签。Ready 表示节点健康状态。

```
lab nodes
```{{exec}}

**验证**

```
lab check 1
```{{exec}}

**排查建议**

先用 `kubectl describe deploy -n kueue-system kueue-controller-manager` 查 nodeSelector，再用 `kubectl describe pods -n kueue-system` 看事件。
