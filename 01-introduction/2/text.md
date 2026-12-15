<details>
<summary>简体中文</summary>

CRD 扩展 Kubernetes。预期 Flavor 和 ClusterQueue 属于集群，LocalQueue 和 Workload 属于命名空间。找出 resourceGroups。

**排查建议**

检查 lab inventory --crds。

</details>

CRDs extend Kubernetes. Expect cluster-scoped flavors and cluster queues, namespaced local queues and workloads. Locate resourceGroups.

**Troubleshooting**

Check lab inventory --crds.

```
kubectl api-resources --api-group=kueue.x-k8s.io
kubectl explain clusterqueue.spec.resourceGroups
```{{exec}}

`lab check 2`{{exec}}
