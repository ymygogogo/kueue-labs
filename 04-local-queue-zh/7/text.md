## 定位不匹配的字段

对照选择器和实时标签。按最初的租户规划，应修复哪一处？

```
kubectl get clusterqueue tenant-b-cq -o json | jq .spec.namespaceSelector
kubectl get ns tenant-b -o json | jq '.metadata.labels["labs.kueue.dev/tenant"]'
```{{exec}}

**预期结果**

> 期望 tenant-b，实际 blocked。

修改队列选择器会影响其他命名空间。这里只恢复误改的标签。

**排查建议**

用 lab queues 核对两条路由。

`lab check 7`{{exec}}
