## Repeat without a label in A

Compare train-default with train-plain. Both omit the queue label and request four GPUs. Read the stored labels in A.

Both source manifests omit queue-name. Compare the persisted labels. This test changes the namespace and available LQ, leaving global policy untouched.

**Apply the change**

`lab remember` · JOB -n NAMESPACE saves metadata.uid locally. A replacement with the same name fails the comparison.

```
kubectl apply -f /opt/kueue-labs/resources/train-default.yaml
lab remember train-default -n tenant-a
```{{exec}}

**Check the admission decision**

```
kubectl get job train-default -n tenant-a -o json |
  jq '{uid:.metadata.uid,labels:.metadata.labels,suspend:.spec.suspend}'
kubectl get workloads.kueue.x-k8s.io -n tenant-a -o json |
  jq '.items[] | {job:[.metadata.ownerReferences[]? | select(.controller) | .name],
    queue:.spec.queueName,
    conditions:[.status.conditions[]? |
      select(.type=="QuotaReserved" or .type=="Admitted") |
      {type,status,reason,message}],
    flavor:[.status.admission.podSetAssignments[]?.flavors]}'
```{{exec}}

**Inspect with kubectl**

```
kubectl get pods -n tenant-a -l batch.kubernetes.io/job-name=train-default -o wide
```{{exec}}

**Expected result**

> The API adds queue-name=default. WaitingForQuota · suspended=true · no Pod.

In this configuration the LocalQueue named default opts the namespace into automatic assignment. Inspect policy before generalizing to another cluster.

Selected fields

```text
kueue.x-k8s.io/queue-name=default
suspend: true
```

**Compare with lab · read only**

`trace ← Job UID` 

```
lab trace train-default -n tenant-a
```{{exec}}

**Verify**

```
lab check 7
```{{exec}}

**Troubleshooting**

Compare the submitted YAML with kubectl get job train-default -n tenant-a -o yaml.

---

View full manifests (optional)

**Job · tenant-a train-default**

`cat /opt/kueue-labs/resources/train-default.yaml`{{exec}}
