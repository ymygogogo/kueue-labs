## Let Kueue choose

Submit another two-GPU Job without the product selector. Both flavors have capacity.

**Apply the change**

```
kubectl apply -f /opt/kueue-labs/resources/train-auto.yaml
```{{exec}}

**Check the admission decision**

```
kubectl get job train-auto -n tenant-a -o json |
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
kubectl get pods -n tenant-a -l batch.kubernetes.io/job-name=train-auto -o wide
```{{exec}}

**Expected result**

> gpu-a100 is assigned. A100 usage rises to 4, H100 stays at 2.

With both flavors available and this queue policy, the first fitting flavor wins.

Compare the original template with the returned Job. The restored selector can contain labels injected from the chosen Flavor.

**Compare with lab · read only**

`lab trace` · JOB -n NAMESPACE selects a Job. Its UID links the Workload and newest owned Pod. Read suspend, QuotaReserved reason, Admitted, assigned Flavor and nodeName. A dash means no value. Queue totals follow.

`jobs ← Job UID` 

```
lab trace train-auto -n tenant-a
lab jobs
```{{exec}}

**Verify**

```
lab check 6
```{{exec}}

**Troubleshooting**

Inspect resourceGroups order on the ClusterQueue.

---

View full manifests (optional)

**Job · tenant-a train-auto**

`cat /opt/kueue-labs/resources/train-auto.yaml`{{exec}}
