## Confirm placement

Which virtual node now hosts the experiment?

**Inspect with kubectl**

```
kubectl get pods -n tenant-a -o wide
kubectl get nodes \
  -o custom-columns='NODE:.metadata.name,GPU:.status.allocatable.nvidia\.com/gpu,MODEL:.metadata.labels.nvidia\.com/gpu\.product'
kubectl get pods -A -o json | jq -r '
  .items[] | select(.spec.nodeName and
    .status.phase!="Succeeded" and .status.phase!="Failed") |
  . as $p | .spec.containers[] |
  .resources.requests["nvidia.com/gpu"] // empty |
  [$p.metadata.name,$p.spec.nodeName,.] | @tsv'
```{{exec}}

**Expected result**

> The original Job owns a Running Pod on an A100 node.

A node name proves binding. Running here is simulated and no training code executes.

Compare nodeName with the node product label. Binding does not establish that a real image pulled or that training started.

**Compare with lab · read only**

`lab gpu` · Per virtual node, TOTAL is allocatable. REQUESTED sums regular container GPU requests of bound, unfinished Pods. FREE subtracts those requests. This estimates room, not utilization.

`trace ← Job UID` 

```
lab trace train-a-02 -n tenant-a
lab gpu
```{{exec}}

**Verify**

```
lab check 9
```{{exec}}

**Troubleshooting**

For a Pending Pod inspect PodScheduled and events.
