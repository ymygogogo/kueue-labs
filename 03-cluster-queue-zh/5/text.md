## 确定是哪种资源不足

汇总两个请求。逐项比较 CPU、内存和 GPU 的需求与额度。

```
kubectl get jobs -n tenant-a -o json | jq '.items[].spec.template.spec.containers[].resources.requests'
kubectl get clusterqueue tenant-a-cq -o json | jq '.status | {flavorsReservation,flavorsUsage}'
```{{exec}}

**预期结果**

> 20 CPU 小于 128，160 GiB 小于 1 TiB，只有 GPU 的 10 超过 8。

只有 GPU 成为瓶颈。预留仍为 6，说明等待中的请求未计入。

**排查建议**

逐项对照 requests 与 nominalQuota。

`lab check 5`{{exec}}
