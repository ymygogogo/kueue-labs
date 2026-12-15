Compare the API scopes and follow the request path. A cluster-wide ClusterQueue can serve LocalQueues in different namespaces.

```
kubectl api-resources --api-group=kueue.x-k8s.io
kubectl explain clusterqueue.spec.resourceGroups
```{{exec}}

**Expected result**

> NAMESPACED is false for ClusterQueue and true for LocalQueue and Workload.

**Troubleshooting**

Check lab inventory --crds.

`lab check 2`{{exec}}
