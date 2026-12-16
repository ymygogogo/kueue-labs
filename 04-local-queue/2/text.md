## Connect A

Create default in tenant-a. Can B see the same queue in its own namespace?

```
kubectl apply -f /opt/kueue-labs/resources/team-a-localqueue.yaml
lab check 2
kubectl get localqueues -A
```{{exec}}

**Expected result**

> Only tenant-a/default exists.

LocalQueue belongs to its namespace.

**Troubleshooting**

Check metadata.namespace.

---

View full manifests (optional)

**LocalQueue · tenant-a default**

`cat /opt/kueue-labs/resources/team-a-localqueue.yaml`{{exec}}
