## Expand temporarily and roll back

Change GPU quota only. Keep both jobs. Note the UID and wait for counters after each change.

### Change only the GPU limit

Read the original UID and proposed manifest. CPU and memory stay fixed as GPU rises from 8 to 16.

`lab capture` · Wait for the named state and save local evidence tied to this queue and Job. Stop on timeout. No cluster writes.

```
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
cat /opt/kueue-labs/resources/team-a-expanded.yaml
kubectl apply -f /opt/kueue-labs/resources/team-a-expanded.yaml
kubectl wait -n tenant-a --for=jsonpath='{.status.active}'=1 job/train-a-02 --timeout=90s
lab capture expanded
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
kubectl get pods -n tenant-a -o wide
kubectl get clusterqueue tenant-a-cq -o json |
  jq '.status | {pendingWorkloads,admittedWorkloads,flavorsReservation,flavorsUsage}'
```{{exec}}

**Expected fields (abridged)**

```text
JOB          UID       SUSPEND
train-a-02   <uid-2>   false
train-six    <uid-1>   false
```

The same UID now has suspend=false. Both Pods have a NODE. Ten used leaves six. Kueue reconsidered the request without adding nodes.

### Simulate pretraining exit

Finish only train-six. Follow completion through quota release.

`lab job complete` · JOB -n NAMESPACE checks ownership, running state, virtual node and resourceVersion before labeling existing simulated Pods action=complete. KWOK reports success.

```
lab job complete train-six -n tenant-a
kubectl wait -n tenant-a --for=condition=Complete job/train-six --timeout=90s
lab capture released
kubectl get workloads.kueue.x-k8s.io -n tenant-a
kubectl get clusterqueue tenant-a-cq -o json |
  jq '.status | {pendingWorkloads,admittedWorkloads,flavorsReservation,flavorsUsage}'
```{{exec}}

Quota stays at 16. Reserved and used drop to four, leaving twelve.

### Restore the normal budget

Four fits the original cap. Reapply the initial manifest.

```
kubectl apply -f /opt/kueue-labs/resources/team-a-clusterqueue.yaml
kubectl describe clusterqueue tenant-a-cq
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
```{{exec}}

Confirm nominalQuota=8, total=4 and unchanged fine-tune UID.

|Phase|Limit|Used|Free|
|---|---:|---:|---:|
|Initial|8|0|8|
|Training|8|6|2|
|Waiting|8|6|2|
|Expanded|16|10|6|
|Training done|16|4|12|
|Restored|8|4|4|

**Expected result**

> The original fine-tune uses four of eight cards, leaving four.

Usage fits the reduced limit. This does not predict eviction behavior when shrinking below usage.

**Troubleshooting**

If still waiting, inspect total demand, Flavor and pending reason.
