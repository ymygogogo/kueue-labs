## Will a second Pod appear?

A submits another four-GPU Job. Note its UID and compare suspended, reason and pod. Look for a Pod belonging to train-a-02.

```
kubectl apply -f /opt/kueue-labs/resources/train-a-02.yaml
lab remember train-a-02 -n tenant-a
lab check 3
lab trace train-a-02 -n tenant-a
kubectl get pods -n tenant-a
```{{exec}}

**Expected result**

> suspended=true · WaitingForQuota · pod=- · A still uses 8/8.

There is no Pod to schedule yet. Kueue keeps the Job suspended because four exceeds the remaining zero.

**Troubleshooting**

Inspect QuotaReserved with kubectl describe workloads -n tenant-a.

---

View full manifests (optional)

**Job · tenant-a train-a-02**

`cat /opt/kueue-labs/resources/train-a-02.yaml`{{exec}}
