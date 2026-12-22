## 按型号盘点

找出 nvidia.com/gpu.product。单台机器最多容纳几卡？

**用 kubectl 观察**

```
kubectl get nodes \
  -o custom-columns='NODE:.metadata.name,GPU:.status.allocatable.nvidia\.com/gpu,MODEL:.metadata.labels.nvidia\.com/gpu\.product'
kubectl get pods -A -o json | jq -r '
  .items[] | select(.spec.nodeName and
    .status.phase!="Succeeded" and .status.phase!="Failed") |
  . as $p | .spec.containers[] |
  .resources.requests["nvidia.com/gpu"] // empty |
  [$p.metadata.name,$p.spec.nodeName,.] | @tsv'
```{{exec}}

**预期结果**

> 两种型号各四台，单机 8 卡。

两种节点声明相同的扩展资源名，产品标签区分型号。

**用 lab 对照 · 只读**

`lab nodes` · 读取 Node 名称、型号、区域和机架标签。Ready 表示节点健康状态。

`lab gpu` · 按虚拟节点统计。TOTAL 取 allocatable，REQUESTED 汇总已绑定且未结束的 Pod 普通容器 GPU 请求。FREE 是两者之差，无法衡量 GPU 实际利用率。

```
lab nodes
lab gpu
```{{exec}}

**验证**

```
lab check 1
```{{exec}}

**排查建议**

用 `kubectl describe pods -n kube-system -l app=kwok-controller` 查控制器事件。
