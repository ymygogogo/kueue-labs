## How can identical names yield different models?

Submit four cards per tenant. Prove routing from jobs, admissions and placement.

### Use the same queue label

Both Jobs label queue-name as default. Check their namespaces.

```
kubectl apply -f /opt/kueue-labs/resources/train-a-02.yaml
kubectl apply -f /opt/kueue-labs/resources/train-b-01.yaml
kubectl wait -n tenant-a --for=jsonpath='{.status.active}'=1 job/train-a-02 --timeout=90s
kubectl wait -n tenant-b --for=jsonpath='{.status.active}'=1 job/train-b-01 --timeout=90s
kubectl get jobs -A -L kueue.x-k8s.io/queue-name
```{{exec}}

The Jobs occupy different namespaces. The label does not name a backend pool.

### Trace assignments to nodes

Read clusterQueue and GPU Flavor from each Workload, then match NODE to model.

```
kubectl get workloads.kueue.x-k8s.io -A -o json | jq '.items[] |
  {job:.metadata.ownerReferences[0].name,cq:.status.admission.clusterQueue,
   assignment:.status.admission.podSetAssignments[]?}'
kubectl get pods -A -l batch.kubernetes.io/job-name -o wide
kubectl get nodes -L nvidia.com/gpu.product
```{{exec}}

**Expected fields (abridged)**

```text
train-a-02  tenant-a-cq  gpu-a100
train-b-01  tenant-b-cq  gpu-h100
```

Expect train-a-02 → tenant-a-cq → gpu-a100 and train-b-01 → tenant-b-cq → gpu-h100.

### Audit both levels

Read reservations and usage on both levels.

```
kubectl get localqueues -A -o json | jq '.items[] | [.metadata.namespace,.status.flavorsReservation,.status.flavorsUsage]'
kubectl get clusterqueues -o json | jq '.items[] | [.metadata.name,.status.flavorsReservation,.status.flavorsUsage]'
```{{exec}}

Each pool has one route here. Compare GPU totals for the same model across levels. Expect four each.

**Expected result**

> A uses four A100s and B four H100s.

A request appears on both local and cluster counters. Adding the two levels would double count it.

**Troubleshooting**

If models match unexpectedly inspect pool names and podSetAssignments.

**Optional shortcut** · `lab queues` lists routes and pools. Inspect namespace labels separately.
