## Occupy eight cards

Keep a pretraining run alive while a researcher submits a smaller experiment.

```
kubectl apply -f /opt/kueue-labs/resources/train-a-01.yaml
lab check 2
lab quota
lab jobs
```{{exec}}

**Expected result**

> USED reaches 8 and FREE reaches 0.

KWOK keeps the simulated Pod running until you signal completion.

**Troubleshooting**

Inspect lab trace train-a-01 -n tenant-a.

---

View full manifests (optional)

**Job · tenant-a train-a-01**

`cat /opt/kueue-labs/resources/train-a-01.yaml`{{exec}}
