LocalQueue 受命名空间约束。两队都使用 default，分别指向各自的 ClusterQueue。预期两个入口都处于 Active。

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
lab queues
```{{exec}}

**预期结果**

> 两个 default 队列指向不同的 ClusterQueue。

**排查建议**

检查 clusterQueue 名称和租户标签。

`lab check 1`{{exec}}
