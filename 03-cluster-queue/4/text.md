## Request four more

Submit four and record its UID. Check whether waiting demand increases USED.

```
kubectl apply -f /opt/kueue-labs/resources/train-a-02.yaml
lab remember train-a-02 -n tenant-a
lab check 4
lab trace train-a-02 -n tenant-a
lab gpu
```{{exec}}

**Expected result**

> WaitingForQuota · USED 6 · FREE 2 · 58 GPUs available on nodes.

The four-GPU request needs a full reservation. It cannot start on the two remaining cards.

**Troubleshooting**

Read the QuotaReserved condition with kubectl describe workloads -n tenant-a.

---

View full manifests (optional)

**Job · tenant-a train-a-02**

`cat /opt/kueue-labs/resources/train-a-02.yaml`{{exec}}
