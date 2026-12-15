开发者向 tenant-a 下的 default 提交任务，LocalQueue 通过 clusterQueue 字段指向 tenant-a-cq。对照上一步的选择器检查命名空间标签。新建入口不会增加配额。

**a**

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: tenant-a
  labels:
    labs.kueue.dev/tenant: tenant-a
```

**lq-a**

```yaml
apiVersion: kueue.x-k8s.io/v1beta2
kind: LocalQueue
metadata:
  name: default
  namespace: tenant-a
spec:
  clusterQueue: tenant-a-cq
```

```
kubectl apply -f /opt/kueue-labs/resources/a.yaml
kubectl apply -f /opt/kueue-labs/resources/lq-a.yaml
kubectl get ns tenant-a --show-labels
kubectl describe localqueue default -n tenant-a
```{{exec}}

**预期结果**

> tenant-a 下的 default 指向 tenant-a-cq，Active=True。

**排查建议**

若入口未激活，分别 describe 两个队列，检查引用名称。

`lab check 5`{{exec}}
