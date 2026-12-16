## Repeat without a label in A

Compare train-default with train-plain. Both omit the queue label and request four GPUs. Read the stored labels in A.

```
kubectl apply -f /opt/kueue-labs/resources/train-default.yaml
lab check 7
kubectl get job train-default -n tenant-a --show-labels
lab trace train-default -n tenant-a
```{{exec}}

**Expected result**

> The API adds queue-name=default. WaitingForQuota · suspended=true · no Pod.

In this configuration the LocalQueue named default opts the namespace into automatic assignment. Inspect policy before generalizing to another cluster.

**Troubleshooting**

Compare the submitted YAML with kubectl get job train-default -n tenant-a -o yaml.

---

View full manifests (optional)

**Job · tenant-a train-default**

`cat /opt/kueue-labs/resources/train-default.yaml`{{exec}}
