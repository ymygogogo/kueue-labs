## Can A use all 64 cards?

Two teams share nodes. Identify their budgets before launching A’s first run.

### Count the available models

Count training nodes by model. Read allocatable on each one.

```
kubectl get nodes -L nvidia.com/gpu.product
kubectl get nodes -o custom-columns='NODE:.metadata.name,GPU:.status.allocatable.nvidia\.com/gpu'
```{{exec}}

**Expected fields (abridged)**

```text
NODE            GPU
gpu-a100-01     8
gpu-h100-01     8
<worker>        <none>
```

Four A100 and four H100 nodes advertise eight each. Capacity is the node total. Allocatable is the scheduling ceiling before subtracting bound requests. Both real nodes lack GPU entries.

### Find both budgets

Follow each namespaced entry to its pool. Compare model, limit and Cohort.

```
kubectl get localqueues -A
kubectl get clusterqueues
kubectl get resourceflavors
kubectl get clusterqueues -o json | jq ' .items[] | {pool:.metadata.name,cohort:.spec.cohortName,flavors:.spec.resourceGroups[0].flavors}'
```{{exec}}

The two defaults target different ClusterQueues. Each gpu-a100 allows eight nvidia.com/gpu units. Cohort is empty.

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

**Expected result**

> A uses eight and B uses zero. The cluster has 56 unrequested cards.

No Cohort connects the pools. Each permits eight concurrent A100 requests.

**Troubleshooting**

Check that default is active and the Job is labeled.
