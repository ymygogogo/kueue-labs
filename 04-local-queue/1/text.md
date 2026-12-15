Create two default queues. Expect each spec.clusterQueue to reference its own pool.

**Troubleshooting**

Check namespaces and mapping.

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
