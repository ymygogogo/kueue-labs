## Request four more

Submit four and record its UID. Check whether waiting demand increases USED.

**Apply the change**

`lab remember` · JOB -n NAMESPACE saves metadata.uid locally. A replacement with the same name fails the comparison.

```
kubectl apply -f /opt/kueue-labs/resources/train-a-02.yaml
lab remember train-a-02 -n tenant-a
```{{exec}}

**Check the admission decision**

```
kubectl get job train-a-02 -n tenant-a -o json |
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
kubectl get pods -n tenant-a -l batch.kubernetes.io/job-name=train-a-02 -o wide
kubectl get nodes \
  -o custom-columns='NODE:.metadata.name,GPU:.status.allocatable.nvidia\.com/gpu,MODEL:.metadata.labels.nvidia\.com/gpu\.product'
kubectl get pods -A -o json | jq -r '
  .items[] | select(.spec.nodeName and
    .status.phase!="Succeeded" and .status.phase!="Failed") |
  . as $p | .spec.containers[] |
  .resources.requests["nvidia.com/gpu"] // empty |
  [$p.metadata.name,$p.spec.nodeName,.] | @tsv'
```{{exec}}

**Expected result**

> WaitingForQuota · USED 6 · FREE 2 · 58 GPUs available on nodes.

The four-GPU request needs a full reservation. It cannot start on the two remaining cards.

Queued demand does not reserve the last two cards. Check the reason, then compare every requested resource.

**Compare with lab · read only**

`lab trace` · JOB -n NAMESPACE selects a Job. Its UID links the Workload and newest owned Pod. Read suspend, QuotaReserved reason, Admitted, assigned Flavor and nodeName. A dash means no value. Queue totals follow.

`lab gpu` · Per virtual node, TOTAL is allocatable. REQUESTED sums regular container GPU requests of bound, unfinished Pods. FREE subtracts those requests. This estimates room, not utilization.

```
lab trace train-a-02 -n tenant-a
lab gpu
```{{exec}}

**Verify**

```
lab check 4
```{{exec}}

**Troubleshooting**

Read the QuotaReserved condition with kubectl describe workloads -n tenant-a.

---

View full manifests (optional)

**Job · tenant-a train-a-02**

`cat /opt/kueue-labs/resources/train-a-02.yaml`{{exec}}
