Expect QuotaReserved and Admitted to be True, gpu-a100 assigned and suspend false. The 8 GPUs count against tenant-a-cq even before binding.

```
kubectl describe workloads -n tenant-a
kubectl get job train -n tenant-a -o yaml
lab status
```{{exec}}

**Expected result**

> Admitted=True · suspend=false · 8 GPUs reserved

**Troubleshooting**

Check queue labels and admission conditions with lab inspect queues.

`lab check 2`{{exec}}
