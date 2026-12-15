A LocalQueue is namespaced. Both teams use default, each pointing to its own ClusterQueue. Expect two active entries.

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

**Expected result**

> Two default queues with distinct ClusterQueue targets.

**Troubleshooting**

Check clusterQueue names and tenant labels.

`lab check 1`{{exec}}
