## 未写队列标签，谁会被接管？

两个未标记 Job 都请求四卡。先观察 B，再让 A 的显式请求占满预算。

### B 没有默认入口

先读无标签 Job，再查询服务端保存的标签、Pod 和 Workload。

```
cat /opt/kueue-labs/resources/train-plain.yaml
kubectl apply -f /opt/kueue-labs/resources/train-plain.yaml
kubectl wait -n tenant-b --for=jsonpath='{.status.active}'=1 job/train-plain --timeout=90s
kubectl get jobs -n tenant-b --show-labels
kubectl get workloads,pods -n tenant-b
```{{exec}}

没有 queue-name，也没有归属该 Job 的 Workload。它使用节点容量，但不计入 A 的额度。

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

### A 有默认入口

再交一份无标签四卡任务，比较提交文件与保存后的 Job。

`lab remember` · 按名称和命名空间将 Job UID 写入实验目录。同名重建后 UID 改变，后续检查会失败。

```
cat /opt/kueue-labs/resources/train-default.yaml
kubectl apply -f /opt/kueue-labs/resources/train-default.yaml
lab remember train-default -n tenant-a
kubectl get job train-default -n tenant-a --show-labels
kubectl get workloads.kueue.x-k8s.io -n tenant-a -o json | jq '.items[] |
  {owner:.metadata.ownerReferences[0].name,queue:.spec.queueName,
   conditions:[.status.conditions[]? | {type,status,reason,message}]}'
```{{exec}}

**预期字段示意（节选）**

```text
train-default
  queue-name: default
  QuotaReserved: False
  reason: WaitingForQuota
```

A 的 queue-name 被补为 default，train-default 等待配额。即使文件中 suspend=false，服务端也可修改。

**预期结果**

> B 的普通任务运行且无对应 Workload。A 的默认任务进入队列等待。

此结论依赖本实验的默认队列行为和控制器配置。生产集群还需核对无标签 Job 的管理策略。

**排查建议**

若 B 也出现 Workload，先查 tenant-b 的 default 和管理策略。
