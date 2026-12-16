## Locate the real controllers

Identify the real worker. Which Pods actually execute code? Compare their NODE column with lab nodes.

```
lab nodes
kubectl get pods -n kueue-system -o wide
kubectl get pods -n kube-system -l app=kwok-controller -o wide
kubectl get deploy kwok-controller -n kube-system -o wide
```{{exec}}

**Expected result**

> The real worker hosts Kueue and KWOK. Eight nodes advertise simulated GPUs.

The Deployments pin controllers to real hardware. KWOK updates virtual Pod status without executing the image.

**Troubleshooting**

Check lab inspect controller and lab inspect kwok.

`lab check 1`{{exec}}
