## 定义 A100 类型

把 gpu-a100 映射到 NVIDIA-A100 和虚拟节点类型。

```
kubectl apply -f /opt/kueue-labs/resources/gpu-a100.yaml
lab check 2
kubectl get resourceflavor gpu-a100 -o json | jq .spec
```{{exec}}

**预期结果**

> nodeLabels 指向 NVIDIA-A100。

nodeTaints 让 Kueue 在准入前检查容忍条件。

**排查建议**

与 gpu-a100-01 的标签逐项对照。

---

查看完整清单（可选）

**ResourceFlavor ·  gpu-a100**

`cat /opt/kueue-labs/resources/gpu-a100.yaml`{{exec}}
