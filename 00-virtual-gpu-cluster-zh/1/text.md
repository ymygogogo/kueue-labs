## 平台有 64 卡，A 队能用多少？

两支团队共用节点。先确认各自的预算，再启动 A 的第一份训练。

### 盘点平台容量

平台有多少台训练节点？按型号数行，再读每台的 allocatable。

```
kubectl get nodes -L nvidia.com/gpu.product
kubectl get nodes -o custom-columns='NODE:.metadata.name,GPU:.status.allocatable.nvidia\.com/gpu'
```{{exec}}

**预期字段示意（节选）**

```text
NODE            GPU
gpu-a100-01     8
gpu-h100-01     8
<worker>        <none>
```

A100、H100 各 4 台，每台 8 卡。capacity 是节点总量，allocatable 是可分配上限，尚未扣除已绑定请求。两个真实节点没有 GPU 字段。

### 找到两支团队的预算

从 Namespace 中的入口找后端。比较两个池的型号、额度和共享组。

```
kubectl get localqueues -A
kubectl get clusterqueues
kubectl get resourceflavors
kubectl get clusterqueues -o json | jq ' .items[] | {pool:.metadata.name,cohort:.spec.cohortName,flavors:.spec.resourceGroups[0].flavors}'
```{{exec}}

两个 default 指向不同的 ClusterQueue。每个 gpu-a100 的 nvidia.com/gpu 都是 8，cohort 为空。

### 启动八卡预训练

先让 train-a-01 占满 A 队。active=1 表示 Job 已有活动 Pod，继续核对节点绑定。

```
kubectl apply -f /opt/kueue-labs/resources/train-a-01.yaml
kubectl wait -n tenant-a --for=jsonpath='{.status.active}'=1 job/train-a-01 --timeout=90s
kubectl get workloads.kueue.x-k8s.io -n tenant-a
kubectl get pods -n tenant-a -o wide
kubectl get clusterqueue tenant-a-cq -o json |
  jq '.status | {pendingWorkloads,admittedWorkloads,flavorsReservation,flavorsUsage}'
```{{exec}}

找 Admitted、Pod 的 NODE、gpu-a100 的 total=8。Pod 刚创建时可能还没有 NODE，重查 Pod 即可。

**预期结果**

> A 已用 8，B 已用 0，集群还可分配 56 卡。

两个队列没有 Cohort，各自最多并发申请 8 张 A100。

**排查建议**

若任务未准入，检查 default 是否 Active 和 Job 的队列标签。
