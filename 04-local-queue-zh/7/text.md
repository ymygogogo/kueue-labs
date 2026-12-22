## 定位不匹配的字段

对照选择器和实时标签。按最初的租户规划，应修复哪一处？

**独立排障** · 只改哪个字段就能恢复 B，且不扩大其他命名空间的权限？

**用 kubectl 观察**

```
kubectl get clusterqueue tenant-b-cq -o json | jq .spec.namespaceSelector
kubectl get ns tenant-b -o json | jq '.metadata.labels["labs.kueue.dev/tenant"]'
```{{exec}}

**预期结果**

> 期望 tenant-b，实际 blocked。

修改队列选择器会影响其他命名空间。这里只恢复误改的标签。

输出节选

```text
selector  tenant-b
label     blocked
```

**验证**

```
lab check 7
```{{exec}}

**排查建议**

用 `kubectl get localqueues.kueue.x-k8s.io -A -o wide` 对照两条引用。
