## Submit outside the queue

Send an unlabeled four-GPU Job to B. Look for a Pod and a Workload with this owner UID.

```
kubectl apply -f /opt/kueue-labs/resources/train-plain.yaml
lab check 5
lab trace train-plain -n tenant-b
kubectl get workloads -n tenant-b
```{{exec}}

**Expected result**

> Pod Running · workload=- · queue=- · A uses zero.

With this release and policy, B’s Job is outside Kueue. It still consumes four node GPUs.

**Troubleshooting**

Check for an unexpected default LocalQueue or a queue label.

---

View full manifests (optional)

**Job · tenant-b train-plain**

`cat /opt/kueue-labs/resources/train-plain.yaml`{{exec}}
