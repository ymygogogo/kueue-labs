## Which unlabeled jobs are managed?

Both unlabeled jobs need four cards. Observe B first, then fill A with an explicit request.

### B has no default route

Read the unlabeled Job and inspect saved labels, Pod and Workload.

```
cat /opt/kueue-labs/resources/train-plain.yaml
kubectl apply -f /opt/kueue-labs/resources/train-plain.yaml
kubectl wait -n tenant-b --for=jsonpath='{.status.active}'=1 job/train-plain --timeout=90s
kubectl get jobs -n tenant-b --show-labels
kubectl get workloads,pods -n tenant-b
```{{exec}}

There is no queue-name or owned Workload. It consumes node capacity outside A’s budget.

### Start eight-card pretraining

Fill A with train-a-01. active=1 means an active Pod exists. Check binding separately.

```
kubectl apply -f /opt/kueue-labs/resources/train-a-01.yaml
kubectl wait -n tenant-a --for=jsonpath='{.status.active}'=1 job/train-a-01 --timeout=90s
kubectl get workloads.kueue.x-k8s.io -n tenant-a
kubectl get pods -n tenant-a -o wide
kubectl get clusterqueue tenant-a-cq -o json |
  jq '.status | {pendingWorkloads,admittedWorkloads,flavorsReservation,flavorsUsage}'
```{{exec}}

Find admission, a Pod NODE and total=8 on gpu-a100. A new Pod may still lack a NODE. Repeat the Pod query.

### A has a default route

Submit another unlabeled four-card job. Compare its file with the stored Job.

`lab remember` · JOB -n NAMESPACE saves metadata.uid locally. A replacement with the same name fails the comparison.

```
cat /opt/kueue-labs/resources/train-default.yaml
kubectl apply -f /opt/kueue-labs/resources/train-default.yaml
lab remember train-default -n tenant-a
kubectl get job train-default -n tenant-a --show-labels
kubectl get workloads.kueue.x-k8s.io -n tenant-a -o json | jq '.items[] |
  {owner:.metadata.ownerReferences[0].name,queue:.spec.queueName,
   conditions:[.status.conditions[]? | {type,status,reason,message}]}'
```{{exec}}

**Expected fields (abridged)**

```text
train-default
  queue-name: default
  QuotaReserved: False
  reason: WaitingForQuota
```

A gains queue-name=default. train-default waits for quota. The server can override suspend=false.

**Expected result**

> B runs without a Workload. A’s defaulted job waits.

These results depend on this defaulting policy and controller configuration. Inspect unqueued Job policy in production.

**Troubleshooting**

If B has a Workload, check its default queue and policy.
