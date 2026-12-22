## 定义两个租户

对照 Namespace 标签和队列的 namespaceSelector。

**动手操作**

```
kubectl apply -f /opt/kueue-labs/resources/tenant-a.yaml
kubectl apply -f /opt/kueue-labs/resources/tenant-b.yaml
```{{exec}}

**用 kubectl 观察**

```
kubectl get ns tenant-a tenant-b --show-labels
kubectl get clusterqueues -o json | jq '.items[].spec.namespaceSelector'
```{{exec}}

**预期结果**

> 两个租户标签值分别为 tenant-a 和 tenant-b。

选择器限定可使用集群队列的命名空间。

**验证**

```
lab check 1
```{{exec}}

**排查建议**

检查 labs.kueue.dev/tenant 键名。

---

查看完整清单（可选）

**Namespace ·  tenant-a**

`cat /opt/kueue-labs/resources/tenant-a.yaml`{{exec}}

**Namespace ·  tenant-b**

`cat /opt/kueue-labs/resources/tenant-b.yaml`{{exec}}
