## Watch controllers reconcile

Release eight GPUs. Follow the events for the waiting Job and inspect the Pod node.

Read the Stage selector first. `simulation=gpu-job` and `action=complete` must both match. A running Pod starts with hold. The command changes the live Pod, leaving the Job template intact. KWOK simulates Succeeded without executing sleep. In production the process exits and kubelet reports status.

**Try it yourself** · A backup Job suddenly waits. Which stored label and namespace policy would you inspect before changing the controller?

**Before the change**

```
kubectl get stages.kwok.x-k8s.io pod-complete -o jsonpath='{.spec.selector.matchLabels}{"\n"}'
kubectl get pods -n tenant-a -l batch.kubernetes.io/job-name=train-a-01 \
  -L labs.kueue.dev/simulation,labs.kueue.dev/action -o wide
```{{exec}}

**Apply the change**

`lab job complete` · JOB -n NAMESPACE checks ownership, running state, virtual node and resourceVersion before labeling existing simulated Pods action=complete. KWOK reports success.

```
lab job complete train-a-01 -n tenant-a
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
kubectl get events -n tenant-a --sort-by=.metadata.creationTimestamp
```{{exec}}

**Expected result**

> Admitted=True · suspended=false · Pod Running · queue usage 4.

Kueue resumes the Job. The Job controller creates a Pod and kube-scheduler binds it. Events may expire, so verify conditions too.

Verify Pod Succeeded → Job Complete → Workload Finished → quota release. The Pod may disappear before you see its updated label. Never bulk-label production Pods.

**Compare with lab · read only**

`trace ← Job UID` 

```
lab trace train-default -n tenant-a
```{{exec}}

**Verify**

```
lab check 8
```{{exec}}

**Troubleshooting**

Inspect kubectl describe workloads -n tenant-a.
