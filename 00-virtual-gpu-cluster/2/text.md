## With 56 free, who starts first?

Submit identical four-card jobs. Predict whether a single global FIFO applies.

### Submit a four-card fine-tune

Use tenant-a/default again. Read UID and suspension, then look for a Pod.

`lab remember` · JOB -n NAMESPACE saves metadata.uid locally. A replacement with the same name fails the comparison.

```
kubectl apply -f /opt/kueue-labs/resources/train-a-02.yaml
lab remember train-a-02 -n tenant-a
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
kubectl get pods -n tenant-a -l batch.kubernetes.io/job-name=train-a-02
```{{exec}}

**Expected fields (abridged)**

```text
JOB           UID        SUSPEND
train-a-01    <uid-1>    false
train-a-02    <uid-2>    true
```

train-a-02 stays suspended with no Pod. The two Jobs have distinct UIDs even though the queue name matches.

### Locate the blocker

Find the second owner and read the QuotaReserved reason.

```
kubectl get workloads.kueue.x-k8s.io -n tenant-a -o json | jq '.items[] |
  {owner:.metadata.ownerReferences[0].name,queue:.spec.queueName,
   conditions:[.status.conditions[]? | {type,status,reason,message}]}'
kubectl get events -n tenant-a --sort-by=.metadata.creationTimestamp | tail -12
```{{exec}}

WaitingForQuota means the reservation failed. With no Pod, inspect admission before node events.

### Change only the team

Request four for B. Compare namespaces, Pods and queue counters.

```
kubectl apply -f /opt/kueue-labs/resources/train-b-01.yaml
kubectl wait -n tenant-b --for=jsonpath='{.status.active}'=1 job/train-b-01 --timeout=90s
kubectl get pods -A -l batch.kubernetes.io/job-name -o wide
kubectl get clusterqueues -o json | jq ' .items[] | [.metadata.name,.status.pendingWorkloads,.status.flavorsUsage]'
```{{exec}}

A has one pending request. B has none. B’s Pod draws on B’s own quota.

**Expected result**

> A waits while B starts. The pools use eight and four.

These jobs draw on independent quotas. The other 52 cluster cards cannot cover A’s shortage.

**Troubleshooting**

Inspect both spec.clusterQueue values.

**Optional shortcut** · `lab trace train-a-02 -n tenant-a` links Job, Workload and the latest Pod by UID.
