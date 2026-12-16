## Give each model a budget

List A100 first and H100 second. Give each 16 GPUs and connect the default queue.

```
kubectl apply -f /opt/kueue-labs/resources/team-a-dual.yaml
kubectl apply -f /opt/kueue-labs/resources/team-a-localqueue.yaml
lab check 4
lab quota
lab queues
```{{exec}}

**Expected result**

> Two rows, each with QUOTA 16 and USED 0.

Each flavor has its own resource counters within this ClusterQueue.

**Troubleshooting**

Inspect Active on tenant-a-cq.

---

View full manifests (optional)

**ClusterQueue ·  tenant-a-cq**

`cat /opt/kueue-labs/resources/team-a-dual.yaml`{{exec}}

**LocalQueue · tenant-a default**

`cat /opt/kueue-labs/resources/team-a-localqueue.yaml`{{exec}}
