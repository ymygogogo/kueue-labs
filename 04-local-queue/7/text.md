## Locate the mismatch

Compare the selector with the live label. Which one should be repaired under the original policy?

**Try it yourself** · Which single field can restore B without widening access for other namespaces?

**Inspect with kubectl**

```
kubectl get clusterqueue tenant-b-cq -o json | jq .spec.namespaceSelector
kubectl get ns tenant-b -o json | jq '.metadata.labels["labs.kueue.dev/tenant"]'
```{{exec}}

**Expected result**

> Expected tenant-b, found blocked.

Changing the queue selector could affect other namespaces. Restore the single incorrect label.

Selected fields

```text
selector  tenant-b
label     blocked
```

**Verify**

```
lab check 7
```{{exec}}

**Troubleshooting**

Compare both targets with `kubectl get localqueues.kueue.x-k8s.io -A -o wide`.
