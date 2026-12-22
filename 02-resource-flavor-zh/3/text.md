## 定义 H100 类型

保留污点，只改变产品型号。

**动手操作**

```
kubectl apply -f /opt/kueue-labs/resources/gpu-h100.yaml
```{{exec}}

**用 kubectl 观察**

```
kubectl get resourceflavor gpu-h100 -o json | jq .spec
```{{exec}}

**预期结果**

> 第二种 Flavor 匹配 NVIDIA-H100。

Flavor 描述资源约束，目前还没有配额。

**验证**

```
lab check 3
```{{exec}}

**排查建议**

核对 NVIDIA-H100 的拼写和大小写。

---

查看完整清单（可选）

**ResourceFlavor ·  gpu-h100**

`cat /opt/kueue-labs/resources/gpu-h100.yaml`{{exec}}
