## Connect the submission queue

Connect tenant-a/default. Predict whether adding an entry point changes the budget.

```
kubectl apply -f /opt/kueue-labs/resources/team-a-localqueue.yaml
lab check 2
lab queues
lab quota
```{{exec}}

**Expected result**

> The budget remains 8, with zero reserved.

A LocalQueue routes requests to the ClusterQueue that owns the budget.

**Troubleshooting**

Compare spec.clusterQueue with tenant-a-cq.

---

View full manifests (optional)

**LocalQueue · tenant-a default**

`cat /opt/kueue-labs/resources/team-a-localqueue.yaml`{{exec}}
