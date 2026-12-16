## Compare equal requests

Send four GPUs per team with no product selector. Read the flavor and node for each.

```
kubectl apply -f /opt/kueue-labs/resources/train-a-02.yaml
kubectl apply -f /opt/kueue-labs/resources/train-b-01.yaml
lab check 4
lab workloads
lab jobs
lab quota
```{{exec}}

**Expected result**

> A → A100 · B → H100 · each uses 4/8.

The two routes assign different flavors even though both Jobs use default.

**Troubleshooting**

Compare the two ClusterQueue flavor lists.

---

View full manifests (optional)

**Job · tenant-a train-a-02**

`cat /opt/kueue-labs/resources/train-a-02.yaml`{{exec}}

**Job · tenant-b train-b-01**

`cat /opt/kueue-labs/resources/train-b-01.yaml`{{exec}}
