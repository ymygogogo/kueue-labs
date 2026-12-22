## Submit outside the queue

Send an unlabeled four-GPU Job to B. Look for a Pod and a Workload with this owner UID.

**Apply the change**

```
kubectl apply -f /opt/kueue-labs/resources/train-plain.yaml
```{{exec}}

**Check the admission decision**

```
kubectl get job train-plain -n tenant-b -o json |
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
kubectl get pods -n tenant-b -l batch.kubernetes.io/job-name=train-plain -o wide
```{{exec}}

**Expected result**

> Pod Running · workload=- · queue=- · A uses zero.

With this release and policy, B’s Job is outside Kueue. It still consumes four node GPUs.

Match the Job UID against Workload owners. B has no default LQ and its unlabeled Job runs outside queue accounting in this configuration.

**Compare with lab · read only**

`lab trace` · JOB -n NAMESPACE selects a Job. Its UID links the Workload and newest owned Pod. Read suspend, QuotaReserved reason, Admitted, assigned Flavor and nodeName. A dash means no value. Queue totals follow.

```
lab trace train-plain -n tenant-b
```{{exec}}

**Verify**

```
lab check 5
```{{exec}}

**Troubleshooting**

Check for an unexpected default LocalQueue or a queue label.

---

View full manifests (optional)

**Job · tenant-b train-plain**

`cat /opt/kueue-labs/resources/train-plain.yaml`{{exec}}
