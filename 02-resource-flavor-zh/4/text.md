## 九卡获批，为什么无法绑定？

A100 还剩十卡。单个 Pod 申请九卡，能用两台机器拼起来吗？

### 检查准入

先确认 Pod 数量和请求，再查 train-large 的条件。

```
cat /opt/kueue-labs/resources/train-large.yaml
kubectl apply -f /opt/kueue-labs/resources/train-large.yaml
kubectl wait -n tenant-a --for=jsonpath='{.status.active}'=1 job/train-large --timeout=90s
kubectl get workloads.kueue.x-k8s.io -n tenant-a -o json | jq '.items[] |
  {owner:.metadata.ownerReferences[0].name,queue:.spec.queueName,
   conditions:[.status.conditions[]? | {type,status,reason,message}]}'
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
```{{exec}}

Admitted=True，suspend=false。活动 Pod 可以处于 Pending。

### 检查调度事件

按 Job 名筛选 Pod，再从 Events 找调度器的判断。

```
kubectl get pods -n tenant-a -o wide
kubectl describe pods -n tenant-a -l batch.kubernetes.io/job-name=train-large
kubectl get events -n tenant-a --sort-by=.metadata.creationTimestamp | tail -12
```{{exec}}

**预期字段示意（节选）**

```text
PodScheduled  False
FailedScheduling
  ... Insufficient nvidia.com/gpu ...
```

NODE 为空，PodScheduled=False。找 FailedScheduling 中的 Insufficient nvidia.com/gpu，其他节点也可能因选择条件被排除。

### 区分准入和绑定

按节点看 GPU 上限，再读队列统计。为何两种口径相差九张？

```
kubectl get nodes -L nvidia.com/gpu.product
kubectl get nodes -o custom-columns='NODE:.metadata.name,GPU:.status.allocatable.nvidia\.com/gpu'
kubectl get clusterqueue tenant-a-cq -o json |
  jq '.status | {pendingWorkloads,admittedWorkloads,flavorsReservation,flavorsUsage}'
```{{exec}}

四个已绑定任务各占两卡。队列还计入九卡请求，因此 total 为 17，集群未绑定的容量为 64−8=56。

**预期结果**

> A100 已准入 15，H100 已准入 2。已绑定请求共 8 卡，另 9 卡未绑定。

每台只有八卡。无论队列剩多少，一个 Pod 都需要在同一节点满足完整请求。

**排查建议**

若暂时没有事件，重查 PodScheduled、reason、message 和 NODE。

**可选捷径** · `lab gpu` 从节点可分配量扣除活跃已绑定 Pod 的 GPU 请求，不测利用率。
