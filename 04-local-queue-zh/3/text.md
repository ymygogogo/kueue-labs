## 有额度却无法接入：修复租户标签

模拟一次误操作。B 的老任务仍在运行，新的一卡任务无法启动。不能删除任务，也不能扩大配额。

### 注入一次错误

仅在实验环境将 tenant-b 的租户标签改为 blocked。提交一张卡并记录身份。

`lab remember` · 按名称和命名空间将 Job UID 写入实验目录。同名重建后 UID 改变，后续检查会失败。

`lab capture` · 等待指定状态并在本地记录队列和任务标识，供页末验收。超时请停下排查，不会改动集群。

```
kubectl label ns tenant-b labs.kueue.dev/tenant=blocked --overwrite
kubectl apply -f /opt/kueue-labs/resources/train-b-02.yaml
lab remember train-b-02 -n tenant-b
lab capture blocked
kubectl get jobs -n tenant-b -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
```{{exec}}

记下 train-b-02 的 UID。只有新任务处于暂停，老任务仍运行。

### 先排额度，再查资格

查等待原因、队列选择器、实际标签及现存 Pod。

```
kubectl get workloads.kueue.x-k8s.io -n tenant-b -o json | jq '.items[] |
  {owner:.metadata.ownerReferences[0].name,queue:.spec.queueName,
   conditions:[.status.conditions[]? | {type,status,reason,message}]}'
kubectl describe clusterqueue tenant-b-cq
kubectl get ns tenant-b --show-labels
kubectl get pods -n tenant-b -o wide
```{{exec}}

**预期字段示意（节选）**

```text
owner: train-b-02
  QuotaReserved: False
  reason: Misconfigured
  labs.kueue.dev/tenant=blocked
```

QuotaReserved=False，reason=Misconfigured。8−4=4，足够容纳 1 卡，但选择器要求 tenant-b，实际为 blocked。

### 只恢复标签

不要重新 apply Job。修复后比较原 UID、两队 Pod 和使用量。

```
kubectl label ns tenant-b labs.kueue.dev/tenant=tenant-b --overwrite
kubectl wait -n tenant-b --for=jsonpath='{.status.active}'=1 job/train-b-02 --timeout=90s
kubectl get jobs -n tenant-b -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
kubectl get pods -A -l batch.kubernetes.io/job-name -o wide
kubectl get clusterqueues -o json | jq '.items[] | [.metadata.name,.status.flavorsUsage]'
```{{exec}}

原 UID 的 suspend=false，B 的新 Pod 落到 H100，A 的任务保持运行。

**预期结果**

> B 的原任务恢复，H100 使用量为 5。A 仍使用 4 张 A100。

恢复匹配关系后控制器重新评估等待任务。增加额度无法修复标签错误。

**排查建议**

若仍等待，按 owner UID 重新核对条件，确认修复的是 Namespace 标签。
