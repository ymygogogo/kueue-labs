## Locate the mismatch

Compare the selector with the live label. Which one should be repaired under the original policy?

```
kubectl get clusterqueue tenant-b-cq -o json | jq .spec.namespaceSelector
kubectl get ns tenant-b -o json | jq '.metadata.labels["labs.kueue.dev/tenant"]'
```{{exec}}

**Expected result**

> Expected tenant-b, found blocked.

Changing the queue selector could affect other namespaces. Restore the single incorrect label.

**Troubleshooting**

Review both queue targets with lab queues.

`lab check 7`{{exec}}
