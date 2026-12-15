<details name="language">
<summary>简体中文</summary>

创建两个同名 LocalQueue。预期 spec.clusterQueue 各指向自己的池。

**排查建议**

核对 Namespace 与映射。

</details>

<details name="language" open>
<summary>English</summary>

Create two default queues. Expect each spec.clusterQueue to reference its own pool.

**Troubleshooting**

Check namespaces and mapping.

</details>


**a**

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: tenant-a
  labels:
    labs.kueue.dev/tenant: tenant-a
```

**b**

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: tenant-b
  labels:
    labs.kueue.dev/tenant: tenant-b
```

**lq-a**

```yaml
apiVersion: kueue.x-k8s.io/v1beta2
kind: LocalQueue
metadata:
  name: default
  namespace: tenant-a
spec:
  clusterQueue: tenant-a-cq
```

**lq-b**

```yaml
apiVersion: kueue.x-k8s.io/v1beta2
kind: LocalQueue
metadata:
  name: default
  namespace: tenant-b
spec:
  clusterQueue: tenant-b-cq
```

```
kubectl apply -f /opt/kueue-labs/resources/a.yaml
kubectl apply -f /opt/kueue-labs/resources/b.yaml
kubectl apply -f /opt/kueue-labs/resources/lq-a.yaml
kubectl apply -f /opt/kueue-labs/resources/lq-b.yaml
kubectl get localqueues -A
```{{exec}}

`lab check 1`{{exec}}
