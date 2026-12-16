## Compare a nine-GPU Pod

A100 has ten cards left in quota. Ask for nine in one Pod. Compare ADMITTED with the Pod event.

```
kubectl apply -f /opt/kueue-labs/resources/train-large.yaml
lab check 9
lab trace train-large -n tenant-a
kubectl describe pods -n tenant-a -l job-name=train-large | tail -6
lab gpu
```{{exec}}

**Expected result**

> Admitted=True · Pod Pending · Insufficient nvidia.com/gpu. 17 admitted, 8 bound.

Quota is enough but a single Pod cannot split across nodes. This time there is a Pod to diagnose.

**Troubleshooting**

Check PodScheduled and compare single-node allocatable with the request.

---

View full manifests (optional)

**Job · tenant-a train-large**

`cat /opt/kueue-labs/resources/train-large.yaml`{{exec}}
