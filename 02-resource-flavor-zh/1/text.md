## 给两种型号各设 16 卡

两个型号都使用 nvidia.com/gpu。如何把它们拆开核算？

### 盘点平台容量

平台有多少台训练节点？按型号数行，再读每台的 allocatable。

```
kubectl get nodes -L nvidia.com/gpu.product
kubectl get nodes -o custom-columns='NODE:.metadata.name,GPU:.status.allocatable.nvidia\.com/gpu'
```{{exec}}

A100、H100 各 4 台，每台 8 卡。capacity 是节点总量，allocatable 是可分配上限，尚未扣除已绑定请求。两个真实节点没有 GPU 字段。

### 把型号和污点写进 Flavor

先检查一个节点的真实标签和污点。nodeLabels 用于匹配，nodeTaints 提醒 Kueue 检查容忍条件。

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

```yaml
apiVersion: kueue.x-k8s.io/v1beta2
kind: ResourceFlavor
metadata:
  name: gpu-h100
spec:
  nodeLabels:
    labs.kueue.dev/node-type: virtual-gpu
    nvidia.com/gpu.product: NVIDIA-H100
  nodeTaints:
    - key: kwok.x-k8s.io/node
      value: fake
      effect: NoSchedule
```

```
kubectl get node gpu-a100-01 -o json | jq '{labels:.metadata.labels,taints:.spec.taints}'
kubectl apply -f /opt/kueue-labs/resources/gpu-a100.yaml
kubectl apply -f /opt/kueue-labs/resources/gpu-h100.yaml
kubectl get resourceflavors
```{{exec}}

两份对象仅选择不同型号。NoSchedule 阻止不容忍污点的新 Pod。这里由 Job 提供 tolerations，Flavor 不会给节点打标签。

### 按型号分账

读 flavors 的顺序和每项 nominalQuota，再创建池。

```
cat /opt/kueue-labs/resources/team-a-dual.yaml
kubectl apply -f /opt/kueue-labs/resources/team-a-dual.yaml
kubectl wait --for=condition=Active clusterqueue/tenant-a-cq --timeout=60s
```{{exec}}

**预期字段示意（节选）**

```text
gpu-a100  nvidia.com/gpu  16
gpu-h100  nvidia.com/gpu  16
```

gpu-a100 排在 gpu-h100 前面。两个 16 卡额度不能拼成单个 32 卡 Pod。

### 接通提交入口

在 tenant-a 创建 default。LocalQueue 的 spec.clusterQueue 指向集群级预算。

```
kubectl apply -f /opt/kueue-labs/resources/team-a-localqueue.yaml
kubectl wait -n tenant-a --for=condition=Active localqueue/default --timeout=60s
kubectl describe localqueue default -n tenant-a
```{{exec}}

找 Cluster Queue = tenant-a-cq 和 Active=True。多个入口指向同一个池时，它们共享该池的额度。

**预期结果**

> 两个 Flavor 共用一个入口，各有 16 卡额度。

Flavor 描述资源属性，ClusterQueue 给每种属性分配额度。

**排查建议**

若 Active=False，先检查 Flavor 是否缺失或拼错。
