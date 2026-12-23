## Investigate the missing Pod

**Try first**

Given tenant-a/train-a-02, prove who is waiting, what is missing and whether the scheduler has a Pod. Try in the terminal first.

**Hint** · Start with Job events, follow the UID to the Workload and check its queue. A reference investigation follows.

### Evidence 1 · suspension

Is the Job suspended? Does a schedulable object exist?

```
kubectl describe job train-a-02 -n tenant-a
kubectl get pods -n tenant-a -l batch.kubernetes.io/job-name=train-a-02
kubectl get events -n tenant-a --sort-by=.metadata.creationTimestamp | tail -12
```{{exec}}

The target is suspended with no Pod. Missing events do not rule out a fault.

### Evidence 2 · who blocked it?

Match Owner References against the UID from the previous page, then inspect conditions.

```
kubectl describe workloads.kueue.x-k8s.io -n tenant-a
kubectl get workloads.kueue.x-k8s.io -n tenant-a -o json | jq '.items[] |
  {owner:.metadata.ownerReferences[0].name,queue:.spec.queueName,
   conditions:[.status.conditions[]? | {type,status,reason,message}]}'
```{{exec}}

**Expected fields (abridged)**

```text
QuotaReserved  False  WaitingForQuota
Admitted       False  NoReservation
```

Find QuotaReserved=False and WaitingForQuota. If Admitted is absent inspect admission too. Missing fields cannot prove success.

### Evidence 3 · budget

Follow default to its pool and compare the fine-tune request with current commitments.

```
kubectl get localqueue default -n tenant-a -o yaml
kubectl get jobs -n tenant-a -o json | jq '.items[] |
  {name:.metadata.name,request:.spec.template.spec.containers[0].resources.requests}'
kubectl get clusterqueue tenant-a-cq -o json |
  jq '.status | {pendingWorkloads,admittedWorkloads,flavorsReservation,flavorsUsage}'
```{{exec}}

tenant-a-cq has eight reserved. Zero left cannot satisfy four. Explain the diagnosis before CHECK, which verifies the incident state only.

**Expected result**

> The original request has no Pod. All eight cards are reserved.

Restarting the scheduler cannot free quota before Pod creation.

**Troubleshooting**

With a Pod, inspect PodScheduled, nodeName and FailedScheduling.
