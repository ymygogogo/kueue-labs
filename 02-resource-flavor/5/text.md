## Pin the model

Submit two identical two-GPU requests with different product selectors. Compare flavor and node.

```
kubectl apply -f /opt/kueue-labs/resources/train-a100.yaml
kubectl apply -f /opt/kueue-labs/resources/train-h100.yaml
lab check 5
lab workloads
lab jobs
lab quota
```{{exec}}

**Expected result**

> A100 and H100 each use two cards.

The Pod selector rules out the other product before quota is reserved.

**Troubleshooting**

Compare the job selector and assigned flavor with lab trace train-h100 -n tenant-a.

---

View full manifests (optional)

**Job · tenant-a train-a100**

`cat /opt/kueue-labs/resources/train-a100.yaml`{{exec}}

**Job · tenant-a train-h100**

`cat /opt/kueue-labs/resources/train-h100.yaml`{{exec}}
