## 关单前确认额度归还

先记录剩余任务占用，再完成它，最后检查集群能否接受下一份请求。

### 确认在用量

核对两个 Job、Pod 和队列。

```
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
kubectl get pods -n tenant-a -o wide
kubectl get clusterqueue tenant-a-cq -o json |
  jq '.status | {pendingWorkloads,admittedWorkloads,flavorsReservation,flavorsUsage}'
```{{exec}}

只有微调仍运行，两份 GPU total 都是 4。

### 核对完成信号

模拟微调进程成功退出。分别向 Job、Workload 和 Pod 确认结果。

```
lab job complete train-a-02 -n tenant-a
kubectl wait -n tenant-a --for=condition=Complete job/train-a-02 --timeout=90s
kubectl get workloads.kueue.x-k8s.io -n tenant-a -o json | jq '.items[] |
  {owner:.metadata.ownerReferences[0].name,queue:.spec.queueName,
   conditions:[.status.conditions[]? | {type,status,reason,message}]}'
kubectl get pods -n tenant-a -o wide
kubectl get pods -n tenant-a -o custom-columns=NAME:.metadata.name,PHASE:.status.phase
```{{exec}}

**预期字段示意（节选）**

```text
train-a-01-<suffix>   Succeeded
train-a-02-<suffix>   Succeeded
```

Job 条件 Complete=True、Workload 条件 Finished=True、Pod phase=Succeeded。kubectl 表格可能显示 Completed。

### 排除残留占用

核对准入和预留两份统计，筛选仍活跃的 Pod。

```
kubectl get clusterqueue tenant-a-cq -o json |
  jq '.status | {pendingWorkloads,admittedWorkloads,flavorsReservation,flavorsUsage}'
kubectl get pods -n tenant-a --field-selector='status.phase!=Succeeded,status.phase!=Failed'
```{{exec}}

flavorsUsage 和 flavorsReservation 都归零，未结束 Pod 列表为空。

**预期结果**

> 两个 Job 已完成，两份 GPU 统计均为 0。

已结束的 Pod 可以留作历史记录，计算当前请求时应排除 Succeeded 和 Failed。

**排查建议**

若统计不归零，按 UID 检查 Finished 和控制器日志。
