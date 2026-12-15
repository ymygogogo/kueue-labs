CRDs extend Kubernetes. Expect cluster-scoped flavors and cluster queues, namespaced local queues and workloads. Locate resourceGroups.

**Troubleshooting**

Check lab inventory --crds.

```
kubectl api-resources --api-group=kueue.x-k8s.io
kubectl explain clusterqueue.spec.resourceGroups
```{{exec}}

`lab check 2`{{exec}}
