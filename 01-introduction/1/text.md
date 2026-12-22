## Locate the real controllers

Compare Pod NODE with Node names. Which worker actually runs both controllers?

**Inspect with kubectl**

```
kubectl get nodes \
  -o custom-columns='NODE:.metadata.name,GPU:.status.allocatable.nvidia\.com/gpu,MODEL:.metadata.labels.nvidia\.com/gpu\.product'
kubectl get pods -n kueue-system -o wide
kubectl get pods -n kube-system -l app=kwok-controller -o wide
kubectl get deploy kwok-controller -n kube-system -o wide
```{{exec}}

**Expected result**

> The real worker hosts Kueue and KWOK. Eight nodes advertise simulated GPUs.

The Deployments pin controllers to real hardware. KWOK updates virtual Pod status without executing the image.

**Compare with lab · read only**

`lab nodes` · Reads Node names and product, zone and rack labels. Ready describes node health.

```
lab nodes
```{{exec}}

**Verify**

```
lab check 1
```{{exec}}

**Troubleshooting**

Check nodeSelector and Pod events with `kubectl describe deploy -n kueue-system kueue-controller-manager` and `kubectl describe pods -n kueue-system`.
