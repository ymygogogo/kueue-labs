## Create tenant identities

Compare each namespace label to the matching namespaceSelector.

**Apply the change**

```
kubectl apply -f /opt/kueue-labs/resources/tenant-a.yaml
kubectl apply -f /opt/kueue-labs/resources/tenant-b.yaml
```{{exec}}

**Inspect with kubectl**

```
kubectl get ns tenant-a tenant-b --show-labels
kubectl get clusterqueues -o json | jq '.items[].spec.namespaceSelector'
```{{exec}}

**Expected result**

> The two labels are tenant-a and tenant-b.

The selector limits which namespaces may use a ClusterQueue.

**Verify**

```
lab check 1
```{{exec}}

**Troubleshooting**

Check the labs.kueue.dev/tenant key.

---

View full manifests (optional)

**Namespace ·  tenant-a**

`cat /opt/kueue-labs/resources/tenant-a.yaml`{{exec}}

**Namespace ·  tenant-b**

`cat /opt/kueue-labs/resources/tenant-b.yaml`{{exec}}
