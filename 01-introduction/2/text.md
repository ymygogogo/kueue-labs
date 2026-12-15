CRD 扩展 Kubernetes。预期 Flavor 和 ClusterQueue 属于集群，LocalQueue 和 Workload 属于命名空间。找出 resourceGroups。

<details>
<summary>English</summary>

CRDs extend Kubernetes. Expect cluster-scoped flavors and cluster queues, namespaced local queues and workloads. Locate resourceGroups.

</details>

```
kubectl api-resources --api-group=kueue.x-k8s.io
kubectl explain clusterqueue.spec.resourceGroups
```{{exec}}

### 验证与排查 / Check and troubleshoot

`lab check 2`{{exec}}

检查 lab inventory --crds。

<details>
<summary>English</summary>

Check lab inventory --crds.

</details>
