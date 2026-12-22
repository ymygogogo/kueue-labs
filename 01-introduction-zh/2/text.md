## 验证 Webhook 会修改请求

向 API 试提交一个指定队列且 suspend=false 的 Job。查看返回字段，然后查询已保存的 Job。

**用 kubectl 观察**

```
kubectl get endpointslices -n kueue-system
sed '/namespace: tenant-a/d' /opt/kueue-labs/resources/train-a-01.yaml | sed 's/suspend: true/suspend: false/' | kubectl create --dry-run=server -n default -f - -o json | jq .spec.suspend
kubectl get jobs -n default
```{{exec}}

**预期结果**

> API 返回 true，试提交没有落库。

Webhook 可以在存储前修改请求。对比输入与返回值，才能验证实际修改行为。

输入先显式改成 suspend=false，服务端返回 true。只看 Webhook 端点或原本就暂停的 Job 都无法证明发生了修改。

**验证**

```
lab check 2
```{{exec}}

**排查建议**

用 `kubectl get endpointslices -n kueue-system -o yaml` 查就绪地址，再核对 Webhook 规则和选择器。
