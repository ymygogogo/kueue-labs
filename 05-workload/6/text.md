## Finish pretraining

Signal success on the blocking Pod only. Leave the waiting Job untouched.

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

> The first Job is Complete and its Workload is Finished.

KWOK updates Pod status. The Job controller and Kueue reconcile asynchronously.

Verify Pod Succeeded → Job Complete → Workload Finished → quota release. The Pod may disappear before you see its updated label. Never bulk-label production Pods.

**Verify**

```
lab check 6
```{{exec}}

**Troubleshooting**

Check the first Pod for Succeeded.
