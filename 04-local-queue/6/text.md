## Request one more GPU

B has four cards left. Submit a one-GPU Job and record its UID. Which condition fails?

**Apply the change**

`lab remember` · JOB -n NAMESPACE saves metadata.uid locally. A replacement with the same name fails the comparison.

```
kubectl apply -f /opt/kueue-labs/resources/train-b-02.yaml
lab remember train-b-02 -n tenant-b
```{{exec}}

**Check the admission decision**

```
kubectl get job train-b-02 -n tenant-b -o json |
  jq '{uid:.metadata.uid,labels:.metadata.labels,suspend:.spec.suspend}'
kubectl get workloads.kueue.x-k8s.io -n tenant-b -o json |
  jq '.items[] | {job:[.metadata.ownerReferences[]? | select(.controller) | .name],
    queue:.spec.queueName,
    conditions:[.status.conditions[]? |
      select(.type=="QuotaReserved" or .type=="Admitted") |
      {type,status,reason,message}],
    flavor:[.status.admission.podSetAssignments[]?.flavors]}'
```{{exec}}

**Inspect with kubectl**

```
kubectl get pods -n tenant-b -l batch.kubernetes.io/job-name=train-b-02 -o wide
```{{exec}}

**Expected result**

> Misconfigured · no Pod · B still uses 4/8.

The namespace fails the membership test despite sufficient quota.

Read the QuotaReserved message. With no new Pod and four GPUs still free, check membership before raising quota.

**Compare with lab · read only**

`lab trace` · JOB -n NAMESPACE selects a Job. Its UID links the Workload and newest owned Pod. Read suspend, QuotaReserved reason, Admitted, assigned Flavor and nodeName. A dash means no value. Queue totals follow.

```
lab trace train-b-02 -n tenant-b
```{{exec}}

**Verify**

```
lab check 6
```{{exec}}

**Troubleshooting**

Read the message on QuotaReserved.

---

View full manifests (optional)

**Job · tenant-b train-b-02**

`cat /opt/kueue-labs/resources/train-b-02.yaml`{{exec}}
