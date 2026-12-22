## Reconcile both accounts

Complete the experiment and compare node requests with queue accounting.

**Before the change**

```
kubectl get stages.kwok.x-k8s.io pod-complete -o jsonpath='{.spec.selector.matchLabels}{"\n"}'
kubectl get pods -n tenant-a -l batch.kubernetes.io/job-name=train-a-02 \
  -L labs.kueue.dev/simulation,labs.kueue.dev/action -o wide
```{{exec}}

**Apply the change**

```
lab job complete train-a-02 -n tenant-a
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

> Both Jobs completed. USED and RESERVED return to 0. All 64 simulated GPUs are free.

Finished Workloads remain available for audit while releasing their quota.

**Compare with lab · read only**

`lab summary` · Combines quota, jobs, workloads and gpu. Separate reads can capture different reconciliation times.

```
lab summary
```{{exec}}

**Verify**

```
lab check 10
```{{exec}}

**Troubleshooting**

Run `kubectl get jobs -A`. Match any remaining usage to active Workloads before assuming a leak.
