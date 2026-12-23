## Deliver two queues named default

Teams want one submission template. Check backend selectors before creating two identically named routes.

### Read eligibility from the pools

Read namespaceSelector and Flavor for both pools.

```
kubectl get clusterqueues
kubectl get clusterqueues -o json | jq '.items[] |
  {pool:.metadata.name,selector:.spec.namespaceSelector,flavors:.spec.resourceGroups[].flavors[].name}'
```{{exec}}

A accepts tenant-a and offers gpu-a100. B accepts tenant-b and offers gpu-h100.

### Create tenants first

metadata.name identifies the object. metadata.labels determines whether the selector matches.

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: tenant-a
  labels:
    labs.kueue.dev/tenant: tenant-a
```

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: tenant-b
  labels:
    labs.kueue.dev/tenant: tenant-b
```

```
kubectl apply -f /opt/kueue-labs/resources/tenant-a.yaml
kubectl apply -f /opt/kueue-labs/resources/tenant-b.yaml
kubectl get ns tenant-a tenant-b --show-labels
```{{exec}}

Check labs.kueue.dev/tenant on both. Names happen to match values, but the selector reads labels.

### Create the routes

Both metadata.name values match. Compare namespace and spec.clusterQueue.

```yaml
apiVersion: kueue.x-k8s.io/v1beta2
kind: LocalQueue
metadata:
  name: default
  namespace: tenant-a
spec:
  clusterQueue: tenant-a-cq
```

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
kubectl apply -f /opt/kueue-labs/resources/team-a-localqueue.yaml
kubectl apply -f /opt/kueue-labs/resources/team-b-localqueue.yaml
kubectl wait -n tenant-a --for=condition=Active localqueue/default --timeout=60s
kubectl wait -n tenant-b --for=condition=Active localqueue/default --timeout=60s
kubectl get localqueues -A -o wide
```{{exec}}

**Expected fields (abridged)**

```text
NAMESPACE   NAME      CLUSTERQUEUE
tenant-a    default   tenant-a-cq
tenant-b    default   tenant-b-cq
```

Distinguish the two rows by NAMESPACE. Record both namespace and name in tickets.

**Expected result**

> Both defaults are active and point to different pools.

LocalQueues are namespaced. Names can repeat and routes targeting the same pool may share quota.

**Troubleshooting**

Check metadata.namespace and spec.clusterQueue for routing errors.
