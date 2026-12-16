## Raise the quota to sixteen

Change nominalQuota from 8 to 16. Leave both Jobs untouched.

```
kubectl apply -f /opt/kueue-labs/resources/team-a-expanded.yaml
lab check 6
lab quota
lab jobs
lab trace train-a-02 -n tenant-a
```{{exec}}

**Expected result**

> Both Running · USED 10 · FREE 6 · same UID.

Kueue rechecks waiting Workloads on the queue update.

**Troubleshooting**

Check the live ClusterQueue and the second Job UID.

---

View full manifests (optional)

**ClusterQueue ·  tenant-a-cq**

`cat /opt/kueue-labs/resources/team-a-expanded.yaml`{{exec}}
