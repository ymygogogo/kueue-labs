## 两个团队都要 default

应用团队希望共用一份提交模板。先核对后端允许的标签，再配置两个同名入口。

### 从平台侧查准入范围

查看两个池的 namespaceSelector 和 Flavor。

```
kubectl get clusterqueues
kubectl get clusterqueues -o json | jq '.items[] |
  {pool:.metadata.name,selector:.spec.namespaceSelector,flavors:.spec.resourceGroups[].flavors[].name}'
```{{exec}}

A 池允许标签值 tenant-a 并提供 gpu-a100，B 池允许 tenant-b 并提供 gpu-h100。

### 先创建租户

metadata.name 用于定位。metadata.labels 决定是否匹配选择器。

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: tenant-a
  labels:
    labs.kueue.dev/tenant: tenant-a
```

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: tenant-b
  labels:
    labs.kueue.dev/tenant: tenant-b
```

```
kubectl apply -f /opt/kueue-labs/resources/tenant-a.yaml
kubectl apply -f /opt/kueue-labs/resources/tenant-b.yaml
kubectl get ns tenant-a tenant-b --show-labels
```{{exec}}

在两个 Namespace 中核对 labs.kueue.dev/tenant。名称碰巧和标签值相同，选择器只比较标签。

### 部署两个入口

两个 metadata.name 相同，比较 namespace 和 spec.clusterQueue。

```yaml
apiVersion: kueue.x-k8s.io/v1beta2
kind: LocalQueue
metadata:
  name: default
  namespace: tenant-a
spec:
  clusterQueue: tenant-a-cq
```

```yaml
apiVersion: kueue.x-k8s.io/v1beta2
kind: LocalQueue
metadata:
  name: default
  namespace: tenant-b
spec:
  clusterQueue: tenant-b-cq
```

```
kubectl apply -f /opt/kueue-labs/resources/team-a-localqueue.yaml
kubectl apply -f /opt/kueue-labs/resources/team-b-localqueue.yaml
kubectl wait -n tenant-a --for=condition=Active localqueue/default --timeout=60s
kubectl wait -n tenant-b --for=condition=Active localqueue/default --timeout=60s
kubectl get localqueues -A -o wide
```{{exec}}

**预期字段示意（节选）**

```text
NAMESPACE   NAME      CLUSTERQUEUE
tenant-a    default   tenant-a-cq
tenant-b    default   tenant-b-cq
```

在 NAMESPACE 列区分两行。将队列名和 Namespace 一起记入工单。

**预期结果**

> 两个 default 都 Active，各自指向不同的 ClusterQueue。

LocalQueue 是命名空间资源。相同名称可以共存，指向同一池时也可能共享额度。

**排查建议**

若映射不正确，先检查 metadata.namespace 和 spec.clusterQueue。
