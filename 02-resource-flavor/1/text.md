Expect exactly one worker labeled a100.

**Troubleshooting**

Check node roles.

```
worker=$(kubectl get nodes -l '!node-role.kubernetes.io/control-plane' -o name)
kubectl label "$worker" labs.kueue.dev/accelerator=a100 --overwrite
kubectl get nodes -L labs.kueue.dev/accelerator
```{{exec}}

`lab check 1`{{exec}}
