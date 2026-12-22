## Connect A

Create default in tenant-a. Can B see the same queue in its own namespace?

**Apply the change**

```
kubectl apply -f /opt/kueue-labs/resources/team-a-localqueue.yaml
```{{exec}}

**Inspect with kubectl**

```
kubectl get localqueues -A
```{{exec}}

**Expected result**

> Only tenant-a/default exists.

LocalQueue belongs to its namespace.

**Verify**

```
lab check 2
```{{exec}}

**Troubleshooting**

Check metadata.namespace.

---

View full manifests (optional)

**LocalQueue · tenant-a default**

`cat /opt/kueue-labs/resources/team-a-localqueue.yaml`{{exec}}
