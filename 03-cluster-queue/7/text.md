## Return six cards

Finish only the larger Job. Compare the quota and the new usage.

Read the Stage selector first. `simulation=gpu-job` and `action=complete` must both match. A running Pod starts with hold. The command changes the live Pod, leaving the Job template intact. KWOK simulates Succeeded without executing sleep. In production the process exits and kubelet reports status.

**Before the change**

```
kubectl get stages.kwok.x-k8s.io pod-complete -o jsonpath='{.spec.selector.matchLabels}{"\n"}'
kubectl get pods -n tenant-a -l batch.kubernetes.io/job-name=train-six \
  -L labs.kueue.dev/simulation,labs.kueue.dev/action -o wide
```{{exec}}

**Apply the change**

`lab job complete` · JOB -n NAMESPACE checks ownership, running state, virtual node and resourceVersion before labeling existing simulated Pods action=complete. KWOK reports success.

```
lab job complete train-six -n tenant-a
```{{exec}}

**Compare the two GPU totals**

```
kubectl get clusterqueues.kueue.x-k8s.io -o json | jq -c '
  .items[] | .metadata.name as $cq |
  .status | {flavorsReservation,flavorsUsage} | to_entries[] |
  .key as $ledger | .value[]? | .name as $flavor |
  .resources[] | select(.name=="nvidia.com/gpu") |
  [$cq,$flavor,$ledger,.total]'
```{{exec}}

**Inspect with kubectl**

```
kubectl get jobs.batch -A --show-labels
kubectl get workloads.kueue.x-k8s.io -A
kubectl get pods -A -l batch.kubernetes.io/job-name -o wide
```{{exec}}

**Expected result**

> QUOTA 16 · USED 4 · FREE 12.

Completion releases the reservation without changing nominalQuota.

Verify Pod Succeeded → Job Complete → Workload Finished → quota release. The Pod may disappear before you see its updated label. Never bulk-label production Pods.

**Compare with lab · read only**

`quota ← CQ status` `jobs ← Job UID` 

```
lab quota
lab jobs
```{{exec}}

**Verify**

```
lab check 7
```{{exec}}

**Troubleshooting**

Look for Finished on the six-GPU Workload.
