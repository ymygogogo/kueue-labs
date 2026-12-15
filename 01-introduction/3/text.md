<details name="language">
<summary>简体中文</summary>

创建不限制节点的 standard。预期只新增资源分类。配额由 ClusterQueue 提供，单独创建 Flavor 不会启动 Pod。

**排查建议**

核对名称与 nodeLabels。

</details>

<details name="language" open>
<summary>English</summary>

Create unconstrained standard. Expect only a new resource class. ClusterQueue supplies quota. A flavor alone starts no Pods.

**Troubleshooting**

Check name and nodeLabels.

</details>


**standard**

```yaml
apiVersion: kueue.x-k8s.io/v1beta2
kind: ResourceFlavor
metadata:
  name: standard
```

```
kubectl apply -f /opt/kueue-labs/resources/standard.yaml
kubectl get resourceflavor standard -o yaml
```{{exec}}

`lab check 3`{{exec}}
