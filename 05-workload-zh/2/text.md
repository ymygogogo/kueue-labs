预期 QuotaReserved 和 Admitted 为 True，分配 gpu-a100，suspend 变为 false。即使绑定尚未完成，8 卡也已计入 tenant-a-cq。

**排查建议**

用 lab inspect queues 核对队列标签和准入条件。

```
kubectl describe workloads -n tenant-a
kubectl get job train -n tenant-a -o yaml
lab status
```{{exec}}

`lab check 2`{{exec}}
