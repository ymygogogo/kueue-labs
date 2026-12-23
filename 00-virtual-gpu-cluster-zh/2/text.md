## 还有 56 卡，谁能先启动？

两队各提交四卡任务。预测是否遵循跨团队的先来先服务。

### 提交四卡微调

第二个请求也走 tenant-a/default。先看 UID 和暂停状态，再看 Pod。

`lab remember` · 按名称和命名空间将 Job UID 写入实验目录。同名重建后 UID 改变，后续检查会失败。

```
kubectl apply -f /opt/kueue-labs/resources/train-a-02.yaml
lab remember train-a-02 -n tenant-a
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
kubectl get pods -n tenant-a -l batch.kubernetes.io/job-name=train-a-02
```{{exec}}

**预期字段示意（节选）**

```text
JOB           UID        SUSPEND
train-a-01    <uid-1>    false
train-a-02    <uid-2>    true
```

train-a-02 保持 suspend=true，没有 Pod。两个 Job 的 UID 不同，即使队列名相同也要分别追踪。

### 定位阻塞层

按 owner 找到第二份任务，查看 QuotaReserved 的 reason。

```
kubectl get workloads.kueue.x-k8s.io -n tenant-a -o json | jq '.items[] |
  {owner:.metadata.ownerReferences[0].name,queue:.spec.queueName,
   conditions:[.status.conditions[]? | {type,status,reason,message}]}'
kubectl get events -n tenant-a --sort-by=.metadata.creationTimestamp | tail -12
```{{exec}}

WaitingForQuota 表明还没拿到配额。没有 Pod 时先检查准入，节点事件无法解释本次等待。

### 只换团队

让 B 申请四卡。比较 Namespace、Pod 和两个池的统计。

```
kubectl apply -f /opt/kueue-labs/resources/train-b-01.yaml
kubectl wait -n tenant-b --for=jsonpath='{.status.active}'=1 job/train-b-01 --timeout=90s
kubectl get pods -A -l batch.kubernetes.io/job-name -o wide
kubectl get clusterqueues -o json | jq ' .items[] | [.metadata.name,.status.pendingWorkloads,.status.flavorsUsage]'
```{{exec}}

A 有一个等待请求，B 没有。B 的 Pod 使用 B 的队列额度。

**预期结果**

> A 的新任务等待，B 启动。两池分别用 8、4 卡。

两队不竞争同一份准入额度。集群剩余 52 张卡也无法直接抵扣 A 的短缺。

**排查建议**

检查两队的 spec.clusterQueue。

**可选捷径** · `lab trace train-a-02 -n tenant-a` 用 UID 串起 Job、Workload 和最近的 Pod。
