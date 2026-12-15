先对照对象作用域，再读请求路径。一个集群级的 ClusterQueue 可以接受来自不同命名空间的 LocalQueue。

```
kubectl api-resources --api-group=kueue.x-k8s.io
kubectl explain clusterqueue.spec.resourceGroups
```{{exec}}

**预期结果**

> ClusterQueue 的 NAMESPACED 为 false，LocalQueue 和 Workload 为 true。

**排查建议**

检查 lab inventory --crds。

`lab check 2`{{exec}}
