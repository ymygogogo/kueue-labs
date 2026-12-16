## Fill A’s queue

Use queue-name=default for A’s eight-GPU Job. Find its Workload, admission and bound node.

```
kubectl apply -f /opt/kueue-labs/resources/train-a-01.yaml
lab check 6
lab trace train-a-01 -n tenant-a
lab gpu
```{{exec}}

**Expected result**

> A uses 8/8 while the nodes have 12 requested GPUs in total.

The extra four are B’s ordinary Job. Node demand can exceed Kueue usage.

**Troubleshooting**

Check lab summary for extra Jobs.

---

View full manifests (optional)

**Job · tenant-a train-a-01**

`cat /opt/kueue-labs/resources/train-a-01.yaml`{{exec}}
