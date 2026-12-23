## 先试提交，再开放入口

区分写入时发生的修改和保存后的异步协调。

### 从规则追到后端

Mutating 可以修改对象，Validating 可拒绝违规配置。检查规则、Service 和后端地址。

```
kubectl get mutatingwebhookconfiguration kueue-mutating-webhook-configuration -o json |
  jq '.webhooks[] | select(.rules[]?.resources[]?=="jobs") | {name,service:.clientConfig.service,rules}'
kubectl get validatingwebhookconfigurations | grep kueue
kubectl get svc,endpointslices -n kueue-system
```{{exec}}

检查 Job 规则的 operations 和 service.name，沿 Service 找非空的 EndpointSlice 地址。

### 相同输入，两种试提交

删除清单中的 Namespace 并把 suspend 设为 false，保留 queue-name。分别让客户端和服务端返回结果。

```
sed '/namespace: tenant-a/d;s/suspend: true/suspend: false/' /opt/kueue-labs/resources/train-a-01.yaml |
  kubectl create -n default --dry-run=client -f - -o json | jq .spec.suspend
sed '/namespace: tenant-a/d;s/suspend: true/suspend: false/' /opt/kueue-labs/resources/train-a-01.yaml |
  kubectl create -n default --dry-run=server -f - -o json | jq .spec.suspend
kubectl get jobs -n default
```{{exec}}

**预期字段示意（节选）**

```text
false
true
```

依次得到 false、true。default 中没有新增 train-a-01。此验证不需要实际运行容器。

### 只给 A 接入 Kueue

两队都有 Namespace，A 独有 A100 八卡池与 default 入口。依次创建依赖。

```yaml
apiVersion: kueue.x-k8s.io/v1beta2
kind: ResourceFlavor
metadata:
  name: gpu-a100
spec:
  nodeLabels:
    labs.kueue.dev/node-type: virtual-gpu
    nvidia.com/gpu.product: NVIDIA-A100
  nodeTaints:
    - key: kwok.x-k8s.io/node
      value: fake
      effect: NoSchedule
```

```
kubectl apply -f /opt/kueue-labs/resources/tenant-a.yaml
kubectl apply -f /opt/kueue-labs/resources/tenant-b.yaml
kubectl apply -f /opt/kueue-labs/resources/gpu-a100.yaml
kubectl apply -f /opt/kueue-labs/resources/team-a-clusterqueue.yaml
kubectl apply -f /opt/kueue-labs/resources/team-a-localqueue.yaml
kubectl wait -n tenant-a --for=condition=Active localqueue/default --timeout=60s
kubectl get localqueues -A
kubectl get clusterqueues
```{{exec}}

tenant-a/default → tenant-a-cq → gpu-a100。B 没有 LocalQueue，留作下一页的控制组。

**预期结果**

> 试提交返回 suspend=true，未保存测试 Job。只有 A 有 default。

Webhook 在 API 请求内修改对象。未持久化的 Job 不会触发后续 Workload 协调。

**排查建议**

检查 webhook 服务选择器、EndpointSlice 的 ready 和证书错误。

**可选捷径** · `lab queues` 汇总集群级和命名空间队列。
