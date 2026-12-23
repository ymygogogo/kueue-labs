## Nine approved, why no placement?

Ten A100 units remain. Can a single nine-card Pod span two machines?

### Check admission

Check replica count and request, then inspect train-large conditions.

```
cat /opt/kueue-labs/resources/train-large.yaml
kubectl apply -f /opt/kueue-labs/resources/train-large.yaml
kubectl wait -n tenant-a --for=jsonpath='{.status.active}'=1 job/train-large --timeout=90s
kubectl get workloads.kueue.x-k8s.io -n tenant-a -o json | jq '.items[] |
  {owner:.metadata.ownerReferences[0].name,queue:.spec.queueName,
   conditions:[.status.conditions[]? | {type,status,reason,message}]}'
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
```{{exec}}

Admitted=True and suspend=false. An active Pod may still be Pending.

### Read scheduler events

Filter Pods by Job name and read scheduler events.

```
kubectl get pods -n tenant-a -o wide
kubectl describe pods -n tenant-a -l batch.kubernetes.io/job-name=train-large
kubectl get events -n tenant-a --sort-by=.metadata.creationTimestamp | tail -12
```{{exec}}

**Expected fields (abridged)**

```text
PodScheduled  False
FailedScheduling
  ... Insufficient nvidia.com/gpu ...
```

NODE is empty and PodScheduled=False. Look for Insufficient nvidia.com/gpu under FailedScheduling. Selectors can also exclude nodes.

### Separate admissions from bindings

Compare node limits with queue totals. Why do counts differ by nine?

```
kubectl get nodes -L nvidia.com/gpu.product
kubectl get nodes -o custom-columns='NODE:.metadata.name,GPU:.status.allocatable.nvidia\.com/gpu'
kubectl get clusterqueue tenant-a-cq -o json |
  jq '.status | {pendingWorkloads,admittedWorkloads,flavorsReservation,flavorsUsage}'
```{{exec}}

Four bound jobs request two each. Queue totals include nine more, giving 17. Unrequested node capacity is 64−8=56.

**Expected result**

> Admission counts 15 A100s and two H100s. Eight GPUs are bound and nine remain unbound.

Each node has eight. A single Pod must fit entirely on one node regardless of queue headroom.

**Troubleshooting**

If events lag inspect PodScheduled, reason, message and NODE.

**Optional shortcut** · `lab gpu` subtracts bound active Pod GPU requests from allocatable. It does not measure utilization.
