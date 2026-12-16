## Request one more GPU

B has four cards left. Submit a one-GPU Job and record its UID. Which condition fails?

```
kubectl apply -f /opt/kueue-labs/resources/train-b-02.yaml
lab remember train-b-02 -n tenant-b
lab check 6
lab trace train-b-02 -n tenant-b
kubectl describe workloads -n tenant-b | tail -22
```{{exec}}

**Expected result**

> Misconfigured · no Pod · B still uses 4/8.

The namespace fails the membership test despite sufficient quota.

**Troubleshooting**

Read the message on QuotaReserved.

---

View full manifests (optional)

**Job · tenant-b train-b-02**

`cat /opt/kueue-labs/resources/train-b-02.yaml`{{exec}}
