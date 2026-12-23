## 修正错误的 V100 请求

研发复制了旧集群的训练模板。先找到无效的约束，再用正确的型号重新提交。

### 复现故障

查看模板硬约束。提交后确认错误状态再继续。

`lab capture` · 等待指定状态并在本地记录队列和任务标识，供页末验收。超时请停下排查，不会改动集群。

```
grep product /opt/kueue-labs/resources/train-invalid.yaml
kubectl apply -f /opt/kueue-labs/resources/train-invalid.yaml
lab capture invalid
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
kubectl get workloads.kueue.x-k8s.io -n tenant-a -o json | jq '.items[] |
  {owner:.metadata.ownerReferences[0].name,queue:.spec.queueName,
   conditions:[.status.conditions[]? | {type,status,reason,message}]}'
```{{exec}}

**预期字段示意（节选）**

```text
train-invalid
  QuotaReserved: False
  reason: NoMatchingFlavor
```

train-invalid 保持暂停。QuotaReserved=False，reason=NoMatchingFlavor。记下 UID。

### 证明问题出在匹配

从节点、Flavor 和 Pod 三个方向验证。

```
kubectl get nodes -l nvidia.com/gpu.product=NVIDIA-V100
kubectl get resourceflavors -o json | jq '.items[].spec.nodeLabels'
kubectl get pods -n tenant-a -l batch.kubernetes.io/job-name=train-invalid
```{{exec}}

没有 V100，两个 Flavor 都不匹配。此时没有 Pod 可以调度。

### 只替换错误任务

仅删除本次实验创建的 train-invalid。对照修正模板的型号后再提交。

```
grep product /opt/kueue-labs/resources/train-corrected.yaml
kubectl delete job train-invalid -n tenant-a --ignore-not-found --cascade=foreground --timeout=90s
kubectl apply -f /opt/kueue-labs/resources/train-corrected.yaml
kubectl wait -n tenant-a --for=jsonpath='{.status.active}'=1 job/train-corrected --timeout=90s
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
kubectl get clusterqueue tenant-a-cq -o json |
  jq '.status | {pendingWorkloads,admittedWorkloads,flavorsReservation,flavorsUsage}'
```{{exec}}

新 UID 对应 train-corrected，A100 总量从 4 增至 6。其他任务不变。

**预期结果**

> 旧任务删除，新任务准入。A100 已用 6，H100 已用 2。

本次换了 Pod 模板并重新提交，属于新 Job。

**排查建议**

先区分 NoMatchingFlavor 和 WaitingForQuota，再决定改标签还是改额度。
