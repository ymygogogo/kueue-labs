## 确认实际落点

四卡实验最终落在哪台虚拟节点？

**用 kubectl 观察**

```
kubectl get pods -n tenant-a -o wide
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

> 原 Job 的 Pod 在 A100 节点上显示 Running。

节点名证明完成了绑定。Running 由 KWOK 模拟，不执行训练代码。

将 nodeName 对应到节点产品标签。绑定成功无法证明真实镜像已拉取或训练已启动。

**用 lab 对照 · 只读**

`lab gpu` · 按虚拟节点统计。TOTAL 取 allocatable，REQUESTED 汇总已绑定且未结束的 Pod 普通容器 GPU 请求。FREE 是两者之差，无法衡量 GPU 实际利用率。

`trace ← Job UID` 

```
lab trace train-a-02 -n tenant-a
lab gpu
```{{exec}}

**验证**

```
lab check 9
```{{exec}}

**排查建议**

若 Pod 为 Pending，检查 PodScheduled 和事件。
