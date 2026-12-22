## Finish the first run

Trigger the simulated exit of train-a-01. Leave both four-GPU Jobs untouched.

Read the Stage selector first. `simulation=gpu-job` and `action=complete` must both match. A running Pod starts with hold. The command changes the live Pod, leaving the Job template intact. KWOK simulates Succeeded without executing sleep. In production the process exits and kubelet reports status.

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
```{{exec}}

**Expected result**

> train-a-01 Complete · its Workload Finished=True.

KWOK reports Pod success. The Job controller completes the Job and Kueue can reuse the reservation immediately.

Verify Pod Succeeded → Job Complete → Workload Finished → quota release. The Pod may disappear before you see its updated label. Never bulk-label production Pods.

**Verify**

```
lab check 5
```{{exec}}

**Troubleshooting**

Compare the two labels to `kubectl describe stages.kwok.x-k8s.io pod-complete`. If the Pod is gone, check the Job condition.
