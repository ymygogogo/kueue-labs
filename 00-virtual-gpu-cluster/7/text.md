## Settle both queues

Complete the two remaining Jobs. Check both RESERVED and USED, then the last GPU row.

**Try it yourself** · Reconstruct node FREE for each submission. Why can it be 56 both before B starts and after pretraining finishes?

**Before the change**

```
kubectl get stages.kwok.x-k8s.io pod-complete -o jsonpath='{.spec.selector.matchLabels}{"\n"}'
kubectl get pods -n tenant-a -l batch.kubernetes.io/job-name=train-a-02 \
  -L labs.kueue.dev/simulation,labs.kueue.dev/action -o wide
kubectl get pods -n tenant-b -l batch.kubernetes.io/job-name=train-b-01 \
  -L labs.kueue.dev/simulation,labs.kueue.dev/action -o wide
```{{exec}}

**Apply the change**

```
lab job complete train-a-02 -n tenant-a
lab job complete train-b-01 -n tenant-b
```{{exec}}

**Inspect with kubectl**

```
kubectl get jobs.batch -A --show-labels
kubectl get workloads.kueue.x-k8s.io -A
kubectl get pods -A -l batch.kubernetes.io/job-name -o wide
kubectl get clusterqueues.kueue.x-k8s.io -o json | jq -c '
  .items[] | .metadata.name as $cq |
  .status | {flavorsReservation,flavorsUsage} | to_entries[] |
  .key as $ledger | .value[]? | .name as $flavor |
  .resources[] | select(.name=="nvidia.com/gpu") |
  [$cq,$flavor,$ledger,.total]'
kubectl get pods -A -o json | jq -r '
  .items[] | select(.spec.nodeName and
    .status.phase!="Succeeded" and .status.phase!="Failed") |
  . as $p | .spec.containers[] |
  .resources.requests["nvidia.com/gpu"] // empty |
  [$p.metadata.name,$p.spec.nodeName,.] | @tsv'
```{{exec}}

**Expected result**

> Three completed Jobs · both queues 0/8 · 64 GPUs free.

Completed objects remain visible for troubleshooting after their GPU requests stop counting.

**Compare with lab · read only**

`lab summary` · Combines quota, jobs, workloads and gpu. Separate reads can capture different reconciliation times.

```
lab summary
```{{exec}}

**Verify**

```
lab check 7
```{{exec}}

**Troubleshooting**

Run `kubectl get jobs,workloads.kueue.x-k8s.io -A` and look for an unfinished owner.
