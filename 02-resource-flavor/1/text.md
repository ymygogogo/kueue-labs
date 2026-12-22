## Count cards by model

Find nvidia.com/gpu.product. How many cards fit on one node?

**Inspect with kubectl**

```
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

> Four nodes of each model, eight GPUs each.

Product labels distinguish nodes that advertise the same nvidia.com/gpu resource.

**Compare with lab · read only**

`lab nodes` · Reads Node names and product, zone and rack labels. Ready describes node health.

`lab gpu` · Per virtual node, TOTAL is allocatable. REQUESTED sums regular container GPU requests of bound, unfinished Pods. FREE subtracts those requests. This estimates room, not utilization.

```
lab nodes
lab gpu
```{{exec}}

**Verify**

```
lab check 1
```{{exec}}

**Troubleshooting**

Check controller events with `kubectl describe pods -n kube-system -l app=kwok-controller`.
