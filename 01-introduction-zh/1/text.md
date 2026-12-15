确认控制器运行在真实 Worker。Webhook 在请求进入 API 时处理 Job，Controller 持续观察状态变化。EndpointSlice 记录可用后端。

```
lab nodes
kubectl get pods -n kueue-system -o wide
kubectl -n kueue-system get deploy,sa,configmaps,svc,endpointslices -o wide
kubectl -n kueue-system logs deploy/kueue-controller-manager --tail=12
lab check webhook
```{{exec}}

**预期结果**

> 控制器在真实 Worker 上，READY 为 1/1，Webhook 检查通过。

**排查建议**

查看 lab inspect webhook 和 Pod 事件。

`lab check 1`{{exec}}
