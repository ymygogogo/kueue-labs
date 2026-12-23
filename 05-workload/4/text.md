## Verify release before closing

Record the remaining commitments, finish the job and verify headroom.

### Confirm current usage

Inspect Jobs, Pods and queue.

```
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
kubectl get pods -n tenant-a -o wide
kubectl get clusterqueue tenant-a-cq -o json |
  jq '.status | {pendingWorkloads,admittedWorkloads,flavorsReservation,flavorsUsage}'
```{{exec}}

Only fine-tuning runs. Both GPU totals read four.

### Verify completion signals

Simulate a successful fine-tune exit. Ask the Job, Workload and Pod independently.

```
lab job complete train-a-02 -n tenant-a
kubectl wait -n tenant-a --for=condition=Complete job/train-a-02 --timeout=90s
kubectl get workloads.kueue.x-k8s.io -n tenant-a -o json | jq '.items[] |
  {owner:.metadata.ownerReferences[0].name,queue:.spec.queueName,
   conditions:[.status.conditions[]? | {type,status,reason,message}]}'
kubectl get pods -n tenant-a -o wide
kubectl get pods -n tenant-a -o custom-columns=NAME:.metadata.name,PHASE:.status.phase
```{{exec}}

**Expected fields (abridged)**

```text
train-a-01-<suffix>   Succeeded
train-a-02-<suffix>   Succeeded
```

Look for Job Complete=True, Workload Finished=True and Pod phase=Succeeded. The default table may show Completed.

### Rule out stale usage

Read both ledgers and filter for nonterminal Pods.

```
kubectl get clusterqueue tenant-a-cq -o json |
  jq '.status | {pendingWorkloads,admittedWorkloads,flavorsReservation,flavorsUsage}'
kubectl get pods -n tenant-a --field-selector='status.phase!=Succeeded,status.phase!=Failed'
```{{exec}}

Both flavorsUsage and flavorsReservation reach zero and no active Pods remain.

**Expected result**

> Both Jobs completed and both GPU ledgers read zero.

Completed Pods may remain as history. Exclude Succeeded and Failed from current requests.

**Troubleshooting**

If counters stay nonzero, inspect Finished by UID and controller logs.
