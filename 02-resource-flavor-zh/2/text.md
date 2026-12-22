## 定义 A100 类型

把 gpu-a100 映射到 NVIDIA-A100 和虚拟节点类型。

Flavor 名称供队列引用。`nodeLabels` 对照节点型号，`nodeTaints` 告诉 Kueue 需要考虑哪些污点。只写容忍条件不能指定型号。

**动手操作**

```
kubectl apply -f /opt/kueue-labs/resources/gpu-a100.yaml
```{{exec}}

**用 kubectl 观察**

```
kubectl get resourceflavor gpu-a100 -o json | jq .spec
```{{exec}}

**预期结果**

> nodeLabels 指向 NVIDIA-A100。

nodeTaints 让 Kueue 在准入前检查容忍条件。

**验证**

```
lab check 2
```{{exec}}

**排查建议**

与 gpu-a100-01 的标签逐项对照。

---

查看完整清单（可选）

**ResourceFlavor ·  gpu-a100**

`cat /opt/kueue-labs/resources/gpu-a100.yaml`{{exec}}
