## 验证 Webhook 会修改请求

向 API 试提交一个指定队列且 suspend=false 的 Job。查看返回字段，然后查询已保存的 Job。

```
kubectl get endpointslices -n kueue-system
sed '/namespace: tenant-a/d' /opt/kueue-labs/resources/train-a-01.yaml | sed 's/suspend: true/suspend: false/' | kubectl create --dry-run=server -n default -f - -o json | jq .spec.suspend
kubectl get jobs -n default
```{{exec}}

**预期结果**

> API 返回 true，试提交没有落库。

Webhook 可以在存储前修改请求。对比输入与返回值，才能验证实际修改行为。

**排查建议**

运行 lab inspect webhook 和 lab check webhook。

`lab check 2`{{exec}}
