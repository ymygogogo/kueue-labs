## Read the reservation decision

Pause before reading the reference commands below. Use only kubectl and jq.

**Try it yourself** · Identify the waiting Job and its Workload by UID. How many GPUs does it request? Which LQ and CQ does it use? Who holds the quota? Explain the missing Pod and predict whose completion would unblock it.

**Find the queue in this namespace**

```
kubectl get localqueues.kueue.x-k8s.io -A -o wide
```{{exec}}

**Read the request and its owner**

```
uid=$(kubectl get job train-a-02 -n tenant-a -o jsonpath='{.metadata.uid}')
echo "$uid"
kubectl get workloads.kueue.x-k8s.io -n tenant-a -o json |
  jq --arg uid "$uid" '
    .items[] | select(any(.metadata.ownerReferences[]?;
      .controller and .kind=="Job" and .uid==$uid)) |
    {name:.metadata.name,queue:.spec.queueName,
     sets:[.spec.podSets[]|{name,count,
       requests:.template.spec.containers[].resources.requests}],
     conditions:.status.conditions,admission:.status.admission}'
kubectl get pods -n tenant-a -l "batch.kubernetes.io/controller-uid=$uid" -o wide
```{{exec}}

**Inspect with kubectl**

```
kubectl get clusterqueues.kueue.x-k8s.io -o json | jq -c '
  .items[] | .metadata.name as $cq |
  .status | {flavorsReservation,flavorsUsage} | to_entries[] |
  .key as $ledger | .value[]? | .name as $flavor |
  .resources[] | select(.name=="nvidia.com/gpu") |
  [$cq,$flavor,$ledger,.total]'
kubectl get jobs -n tenant-a -o json |
  jq '.items[] | {job:.metadata.name,suspend:.spec.suspend,
    requests:.spec.template.spec.containers[].resources.requests}'
kubectl get events -n tenant-a --sort-by=.metadata.creationTimestamp
```{{exec}}

**Expected result**

> QuotaReserved is False. Four waiting cards do not raise USED above 8.

Conditions describe current state. Events may expire or be combined.

Follow train-a-02 → default → tenant-a-cq. The single PodSet requests four GPUs. train-a-01 holds all eight, so the Job stays suspended. Finish train-a-01 in the next step.

**Compare with lab · read only**

`lab workloads` · Matches Workloads to tenant Jobs by controller UID. ADMITTED comes from Admitted, REASON from QuotaReserved, FLAVOR from the first PodSet assignment.

`quota ← CQ status` 

```
lab workloads
lab quota
```{{exec}}

**Verify**

```
lab check 5
```{{exec}}

**Troubleshooting**

Read the Workload conditions with kubectl describe workload -n tenant-a.
