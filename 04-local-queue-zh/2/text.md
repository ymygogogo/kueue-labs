## 同名入口如何分配不同型号？

各交一份四卡请求。用任务、准入记录和落点证明路由正确。

### 使用相同队列标签

两份 Job 的 queue-name 都是 default，注意 Namespace。

```
kubectl apply -f /opt/kueue-labs/resources/train-a-02.yaml
kubectl apply -f /opt/kueue-labs/resources/train-b-01.yaml
kubectl wait -n tenant-a --for=jsonpath='{.status.active}'=1 job/train-a-02 --timeout=90s
kubectl wait -n tenant-b --for=jsonpath='{.status.active}'=1 job/train-b-01 --timeout=90s
kubectl get jobs -A -L kueue.x-k8s.io/queue-name
```{{exec}}

两份 Job 在不同命名空间。标签本身不包含后端池名。

### 从分配追到节点

从 Workload 查 clusterQueue 和 GPU Flavor，再按 NODE 验证型号。

```
kubectl get workloads.kueue.x-k8s.io -A -o json | jq '.items[] |
  {job:.metadata.ownerReferences[0].name,cq:.status.admission.clusterQueue,
   assignment:.status.admission.podSetAssignments[]?}'
kubectl get pods -A -l batch.kubernetes.io/job-name -o wide
kubectl get nodes -L nvidia.com/gpu.product
```{{exec}}

**预期字段示意（节选）**

```text
train-a-02  tenant-a-cq  gpu-a100
train-b-01  tenant-b-cq  gpu-h100
```

train-a-02 → tenant-a-cq → gpu-a100。train-b-01 → tenant-b-cq → gpu-h100。

### 核对两层统计

分别读取入口和后端的预留、使用量。

```
kubectl get localqueues -A -o json | jq '.items[] | [.metadata.namespace,.status.flavorsReservation,.status.flavorsUsage]'
kubectl get clusterqueues -o json | jq '.items[] | [.metadata.name,.status.flavorsReservation,.status.flavorsUsage]'
```{{exec}}

本例每个池只有一个入口。按同一型号核对两层 GPU total，都应为 4。

**预期结果**

> A 使用 4 张 A100，B 使用 4 张 H100。

同一个请求会同时反映在入口和后端的统计里，将两层相加会重复计数。

**排查建议**

若两队型号相同，沿入口检查池名和 podSetAssignments。

**可选捷径** · `lab queues` 汇总入口和池。故障时仍需查 Namespace 标签。
