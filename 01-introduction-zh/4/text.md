## 验证接管后的自动恢复

避免重复提交。让八卡预训练退出并还原各控制器的工作顺序。

### 保存现场

先核对暂停任务身份和额度。

```
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
kubectl get clusterqueue tenant-a-cq -o json |
  jq '.status | {pendingWorkloads,admittedWorkloads,flavorsReservation,flavorsUsage}'
```{{exec}}

记下 train-default 的 UID。当前预留 8，pendingWorkloads=1。

### 仅结束占用者

等待原微调 Job 恢复，再检查 UID 和条件。

`lab job complete` · 输入 Job 名和命名空间。核对 UID、运行状态、虚拟节点和资源版本后修改现有模拟 Pod 的 action 标签，触发 KWOK 上报成功。

```
lab job complete train-a-01 -n tenant-a
kubectl wait -n tenant-a --for=condition=Complete job/train-a-01 --timeout=90s
kubectl wait -n tenant-a --for=jsonpath='{.status.active}'=1 job/train-default --timeout=90s
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
kubectl get workloads.kueue.x-k8s.io -n tenant-a -o json | jq '.items[] |
  {owner:.metadata.ownerReferences[0].name,queue:.spec.queueName,
   conditions:[.status.conditions[]? | {type,status,reason,message}]}'
```{{exec}}

原 UID 恢复，Admitted=True，Job 不再暂停。

### 从事件还原路径

按时间阅读事件，再确认两队 Pod 和 A 的用量。

```
kubectl get events -n tenant-a --sort-by=.metadata.creationTimestamp | tail -12
kubectl get pods -A -l batch.kubernetes.io/job-name -o wide
kubectl get clusterqueue tenant-a-cq -o json |
  jq '.status | {pendingWorkloads,admittedWorkloads,flavorsReservation,flavorsUsage}'
```{{exec}}

**预期字段示意（节选）**

```text
SuccessfulCreate  job/train-default
Scheduled         pod/train-default-<id>
```

找 SuccessfulCreate 与 Scheduled。事件可能过期，用 Pod 的 NODE 和队列 total=4 复核。

```text
API Server → Webhook → Job
  → Kueue → Workload → Admission
  → Job resumed → Pod → Scheduler
  → KWOK
```

**预期结果**

> A 的原默认任务使用 4 卡，B 的普通任务仍在运行。

Kueue 恢复 Job，Job Controller 创建 Pod，调度器绑定节点，KWOK 上报模拟状态。

**排查建议**

若已准入但没有 Pod，查看 Job 事件、suspend 和控制器日志。
