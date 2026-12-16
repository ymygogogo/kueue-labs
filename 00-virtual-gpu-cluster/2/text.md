## Use all of A’s budget

A starts pretraining. Will this consume the entire cluster or just A’s budget?

```
kubectl apply -f /opt/kueue-labs/resources/train-a-01.yaml
lab check 2
lab jobs
lab quota
lab gpu
```{{exec}}

**Expected result**

> train-a-01 Running · A 8/8 · B 0/8 · 56 GPUs free.

A Pod bound to one A100 node. The other three A100 nodes still offer 24 GPUs.

**Troubleshooting**

Check the assigned node with lab trace train-a-01 -n tenant-a.

---

View full manifests (optional)

**Job · tenant-a train-a-01**

`cat /opt/kueue-labs/resources/train-a-01.yaml`{{exec}}
