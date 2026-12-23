## Can A resume without resubmitting?

Free eight for A while B continues. Return both budgets before handover.

### Release quota and follow recovery

Note the four-card UID. Simulate only the eight-card exit and wait for an active fine-tuning Pod.

`lab job complete` · JOB -n NAMESPACE checks ownership, running state, virtual node and resourceVersion before labeling existing simulated Pods action=complete. KWOK reports success.

```
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
lab job complete train-a-01 -n tenant-a
kubectl wait -n tenant-a --for=condition=Complete job/train-a-01 --timeout=90s
kubectl wait -n tenant-a --for=jsonpath='{.status.active}'=1 job/train-a-02 --timeout=90s
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
```{{exec}}

train-a-01 completes. The same train-a-02 UID changes from suspended to resumed.

### Check B stayed up

Wait for both four-card Pods to bind and read usage.

`lab capture` · Wait for the named state and save local evidence tied to this queue and Job. Stop on timeout. No cluster writes.

```
lab capture resumed
kubectl get pods -A -l batch.kubernetes.io/job-name -o wide
kubectl get clusterqueues -o json | jq ' .items[].status.flavorsUsage'
```{{exec}}

Two running Pods hold four each. The pending request received quota automatically.

### Close both runs

Finish the remaining jobs. Read completions and queue status.

```
lab job complete train-a-02 -n tenant-a
kubectl wait -n tenant-a --for=condition=Complete job/train-a-02 --timeout=90s
lab job complete train-b-01 -n tenant-b
kubectl wait -n tenant-b --for=condition=Complete job/train-b-01 --timeout=90s
kubectl get jobs -A
kubectl get clusterqueues -o json | jq ' .items[].status.flavorsReservation'
```{{exec}}

**Expected fields (abridged)**

```text
tenant-a-cq  gpu-a100  total=0
tenant-b-cq  gpu-a100  total=0
```

Both GPU reservations return to zero. Node allocatable remains eight per virtual node.

**Expected result**

> All three Jobs finish, both totals return to zero and all 64 cards are free.

Objects may persist after completion. Read queue counters and nonterminal Pods to measure commitments.

**Troubleshooting**

Inspect QuotaReserved and Admitted on train-a-02 if it does not resume.
