## Verify automatic resumption

Avoid duplicate submissions. Finish pretraining and reconstruct controller responsibilities.

### Inspect the incident

Read the suspended identity and quota.

```
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
kubectl get clusterqueue tenant-a-cq -o json |
  jq '.status | {pendingWorkloads,admittedWorkloads,flavorsReservation,flavorsUsage}'
```{{exec}}

Note train-default’s UID. Eight are reserved with one pending Workload.

### Finish only the incumbent

Wait for the original fine-tune to resume and inspect identity and conditions.

`lab job complete` · JOB -n NAMESPACE checks ownership, running state, virtual node and resourceVersion before labeling existing simulated Pods action=complete. KWOK reports success.

```
lab job complete train-a-01 -n tenant-a
kubectl wait -n tenant-a --for=condition=Complete job/train-a-01 --timeout=90s
kubectl wait -n tenant-a --for=jsonpath='{.status.active}'=1 job/train-default --timeout=90s
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
kubectl get workloads.kueue.x-k8s.io -n tenant-a -o json | jq '.items[] |
  {owner:.metadata.ownerReferences[0].name,queue:.spec.queueName,
   conditions:[.status.conditions[]? | {type,status,reason,message}]}'
```{{exec}}

The same UID is active with Admitted=True and suspend=false.

### Reconstruct the path

Read events in time order, then check both teams and A’s usage.

```
kubectl get events -n tenant-a --sort-by=.metadata.creationTimestamp | tail -12
kubectl get pods -A -l batch.kubernetes.io/job-name -o wide
kubectl get clusterqueue tenant-a-cq -o json |
  jq '.status | {pendingWorkloads,admittedWorkloads,flavorsReservation,flavorsUsage}'
```{{exec}}

**Expected fields (abridged)**

```text
SuccessfulCreate  job/train-default
Scheduled         pod/train-default-<id>
```

Look for SuccessfulCreate and Scheduled. Events expire. Verify Pod NODE and queue total=4.

```text
API Server → Webhook → Job
  → Kueue → Workload → Admission
  → Job resumed → Pod → Scheduler
  → KWOK
```

**Expected result**

> A’s original defaulted job uses four cards while B continues running.

Kueue resumes the Job, the Job controller creates a Pod, the scheduler binds it and KWOK reports simulated status.

**Troubleshooting**

If admitted without Pods, inspect Job events, suspend and controller logs.
