## 交付八卡 A100 资源池

平台还有 64 张卡，怎样只授权团队 A 使用其中八张 A100？验收时还不能有任务占用。

### 盘点平台容量

平台有多少台训练节点？按型号数行，再读每台的 allocatable。

```
kubectl get nodes -L nvidia.com/gpu.product
kubectl get nodes -o custom-columns='NODE:.metadata.name,GPU:.status.allocatable.nvidia\.com/gpu'
```{{exec}}

A100、H100 各 4 台，每台 8 卡。capacity 是节点总量，allocatable 是可分配上限，尚未扣除已绑定请求。两个真实节点没有 GPU 字段。

### 确认适用的节点

检查安装时提供的 Flavor 及租户标签。

```
kubectl get resourceflavor gpu-a100 -o yaml
kubectl get ns tenant-a --show-labels
```{{exec}}

nodeLabels 选择 NVIDIA-A100，nodeTaints 描述节点的 NoSchedule 污点，任务需容忍它。Namespace 的租户标签应为 tenant-a。

### 配置三种配额

namespaceSelector 限定可接入的 Namespace。coveredResources 列出共同核算的资源，每项 nominalQuota 独立生效。先读配置，再应用。

```yaml
apiVersion: kueue.x-k8s.io/v1beta2
kind: ClusterQueue
metadata:
  name: tenant-a-cq
spec:
  namespaceSelector:
    matchLabels:
      labs.kueue.dev/tenant: tenant-a
  resourceGroups:
    - coveredResources: [cpu, memory, nvidia.com/gpu]
      flavors:
        - name: gpu-a100
          resources:
            - name: cpu
              nominalQuota: "128"
            - name: memory
              nominalQuota: 1Ti
            - name: nvidia.com/gpu
              nominalQuota: "8"
```

```
kubectl apply -f /opt/kueue-labs/resources/team-a-clusterqueue.yaml
kubectl wait --for=condition=Active clusterqueue/tenant-a-cq --timeout=60s
kubectl describe clusterqueue tenant-a-cq
```{{exec}}

**预期字段示意（节选）**

```text
Type: Active
Status: True
gpu-a100 / nvidia.com/gpu
  nominalQuota: 8
  reserved: 0   used: 0
```

Spec 声明 128 CPU、1 TiB 和 8 卡。Status 由控制器写入，找 Active=True 和 gpu-a100 的两份 Total=0。缺行时等待同步。

### 接通提交入口

在 tenant-a 创建 default。LocalQueue 的 spec.clusterQueue 指向集群级预算。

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
kubectl apply -f /opt/kueue-labs/resources/team-a-localqueue.yaml
kubectl wait -n tenant-a --for=condition=Active localqueue/default --timeout=60s
kubectl describe localqueue default -n tenant-a
```{{exec}}

找 Cluster Queue = tenant-a-cq 和 Active=True。多个入口指向同一个池时，它们共享该池的额度。

**预期结果**

> 入口 Active，A100 额度 8，预留和使用均为 0。

没有 Cohort，团队无法从其他队列借卡。队列限制并发请求，节点仍可由其他团队共享。

**排查建议**

若队列不 Active，检查 Flavor 名称和 describe 中的 Conditions。
