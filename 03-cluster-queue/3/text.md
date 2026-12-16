## Reserve six cards

Submit six. Read RESERVED, USED and FREE after admission.

```
kubectl apply -f /opt/kueue-labs/resources/train-six.yaml
lab check 3
lab quota
lab jobs
```{{exec}}

**Expected result**

> RESERVED 6 · USED 6 · FREE 2.

Reservation accounts for commitments. Usage accounts for admitted demand. They agree after this Job starts.

**Troubleshooting**

Inspect lab trace train-six -n tenant-a.

---

View full manifests (optional)

**Job · tenant-a train-six**

`cat /opt/kueue-labs/resources/train-six.yaml`{{exec}}
