## Reuse the name in B

Reuse default in tenant-b but point spec.clusterQueue to tenant-b-cq.

```
kubectl apply -f /opt/kueue-labs/resources/team-b-localqueue.yaml
lab check 3
lab queues
```{{exec}}

**Expected result**

> Both default queues are active with distinct targets.

The Job namespace disambiguates the queue label.

**Troubleshooting**

Describe default separately in both namespaces.

---

View full manifests (optional)

**LocalQueue · tenant-b default**

`cat /opt/kueue-labs/resources/team-b-localqueue.yaml`{{exec}}
