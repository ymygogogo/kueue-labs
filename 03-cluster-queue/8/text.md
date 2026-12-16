## Restore the original budget

Usage is now below eight. Restore the original manifest and check the surviving Job.

```
kubectl apply -f /opt/kueue-labs/resources/team-a-clusterqueue.yaml
lab check 8
lab quota
lab jobs
```{{exec}}

**Expected result**

> QUOTA 8 · USED 4 · FREE 4.

The running request fits both budgets. This test covers a reduction above current usage.

**Troubleshooting**

Verify train-six completed before reducing the quota.

---

View full manifests (optional)

**ClusterQueue ·  tenant-a-cq**

`cat /opt/kueue-labs/resources/team-a-clusterqueue.yaml`{{exec}}
