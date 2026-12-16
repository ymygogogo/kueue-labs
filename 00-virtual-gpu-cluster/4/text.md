## Change only the tenant

Submit the same demand under B’s default queue. Does the older request in A block it?

```
kubectl apply -f /opt/kueue-labs/resources/train-b-01.yaml
lab check 4
lab jobs
lab quota
lab workloads
```{{exec}}

**Expected result**

> A’s second Job stays Queued. B runs with 4/8.

The two ClusterQueues account independently. Both select A100, so the difference comes from the tenant budget.

**Troubleshooting**

Compare both LocalQueue targets with lab queues.

---

View full manifests (optional)

**Job · tenant-b train-b-01**

`cat /opt/kueue-labs/resources/train-b-01.yaml`{{exec}}
