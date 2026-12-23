## 独立排障：为什么没有 Pod？

**先独立尝试**

只凭 tenant-a/train-a-02，给出三个证据：谁在等待、缺什么、调度器有没有收到 Pod。先在右侧终端自己查询。

**提示** · 先找 Job 事件，再按 UID 查 Workload。最后核对队列。以下是参考排查路径。

### 第一条证据：暂停

检查 Job 是否在等待，是否已有调度对象。

```
kubectl describe job train-a-02 -n tenant-a
kubectl get pods -n tenant-a -l batch.kubernetes.io/job-name=train-a-02
kubectl get events -n tenant-a --sort-by=.metadata.creationTimestamp | tail -12
```{{exec}}

目标任务处于暂停状态，Pod 查询为空。没有 Events 也不能排除故障。

### 第二条证据：谁拒绝了请求？

用上一页 UID 在 describe 中核对 Owner References，再读条件。

```
kubectl describe workloads.kueue.x-k8s.io -n tenant-a
kubectl get workloads.kueue.x-k8s.io -n tenant-a -o json | jq '.items[] |
  {owner:.metadata.ownerReferences[0].name,queue:.spec.queueName,
   conditions:[.status.conditions[]? | {type,status,reason,message}]}'
```{{exec}}

**预期字段示意（节选）**

```text
QuotaReserved  False  WaitingForQuota
Admitted       False  NoReservation
```

找 QuotaReserved=False 和 WaitingForQuota。尚未出现 Admitted 时也要检查 admission 字段，不能把缺失解释为成功。

### 第三条证据：预算

沿 default 找到池，再核对微调请求和当前占用。

```
kubectl get localqueue default -n tenant-a -o yaml
kubectl get jobs -n tenant-a -o json | jq '.items[] |
  {name:.metadata.name,request:.spec.template.spec.containers[0].resources.requests}'
kubectl get clusterqueue tenant-a-cq -o json |
  jq '.status | {pendingWorkloads,admittedWorkloads,flavorsReservation,flavorsUsage}'
```{{exec}}

池名 tenant-a-cq。八卡已预留，剩余 0 小于请求 4。请先口述诊断再点 CHECK，本页仅验证故障现场。

**预期结果**

> 原任务没有 Pod，等待原因是八卡额度已占满。

尚未创建 Pod 时，重启调度器不会释放队列额度。

**排查建议**

若已有 Pod，转查 PodScheduled、nodeName 和 FailedScheduling。
