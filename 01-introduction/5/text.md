A developer submits to default in tenant-a. The LocalQueue points to tenant-a-cq. Compare the namespace label with the selector from the previous step. The LocalQueue adds no extra quota.

**a**

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: tenant-a
  labels:
    labs.kueue.dev/tenant: tenant-a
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

```
kubectl apply -f /opt/kueue-labs/resources/a.yaml
kubectl apply -f /opt/kueue-labs/resources/lq-a.yaml
kubectl get ns tenant-a --show-labels
kubectl describe localqueue default -n tenant-a
```{{exec}}

**Expected result**

> tenant-a/default → tenant-a-cq · Active=True

**Troubleshooting**

If the queue is inactive, describe both queues and compare their names.

`lab check 5`{{exec}}
