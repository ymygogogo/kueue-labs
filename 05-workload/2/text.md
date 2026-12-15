Expect QuotaReserved and Admitted to be True, gpu-a100 assigned and suspend false. The 8 GPUs count against tenant-a-cq even before binding.

**Troubleshooting**

Check queue labels and admission conditions with lab inspect queues.

```
kubectl describe workloads -n tenant-a
kubectl get job train -n tenant-a -o yaml
lab status
```{{exec}}

`lab check 2`{{exec}}
