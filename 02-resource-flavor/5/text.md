Restore the label without replacing the Job. Expect both Pods running after a scheduling retry.

**Troubleshooting**

Check image pulls and node capacity.

```
worker=$(kubectl get nodes -l '!node-role.kubernetes.io/control-plane' -o name)
kubectl label "$worker" labs.kueue.dev/accelerator=a100 --overwrite
kubectl -n tenant-a get pods -o wide
```{{exec}}

`lab check 5`{{exec}}
