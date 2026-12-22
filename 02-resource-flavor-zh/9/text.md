## 对照单机九卡请求

A100 配额还剩 10 卡。让单个 Pod 申请 9 卡，对照 ADMITTED 和 Pod 事件。

**独立排障** · 再加一台八卡节点能解决这个单 Pod 的问题吗？可以调整哪项请求？

**动手操作**

```
kubectl apply -f /opt/kueue-labs/resources/train-large.yaml
```{{exec}}

**查看准入条件与分配结果**

```
kubectl get workloads.kueue.x-k8s.io -A -o json | jq '
  .items[] | {name:.metadata.name, queue:.spec.queueName,
    conditions:[.status.conditions[]? | {type,status,reason,message}],
    assignments:.status.admission.podSetAssignments}'
kubectl get clusterqueues.kueue.x-k8s.io -o json | jq -c '
  .items[] | .metadata.name as $cq |
  .status | {flavorsReservation,flavorsUsage} | to_entries[] |
  .key as $ledger | .value[]? | .name as $flavor |
  .resources[] | select(.name=="nvidia.com/gpu") |
  [$cq,$flavor,$ledger,.total]'
```{{exec}}

**用 kubectl 观察**

```
kubectl get pods -A -o json | jq -r '
  .items[] | select(.spec.nodeName and
    .status.phase!="Succeeded" and .status.phase!="Failed") |
  . as $p | .spec.containers[] |
  .resources.requests["nvidia.com/gpu"] // empty |
  [$p.metadata.name,$p.spec.nodeName,.] | @tsv'
kubectl describe pods -n tenant-a -l batch.kubernetes.io/job-name=train-large
```{{exec}}

**预期结果**

> 已准入，Pod 却处于 Pending，原因 Insufficient nvidia.com/gpu。准入 17 卡，绑定 8 卡。

队列额度充足，单个 Pod 无法跨节点拼卡。这次已经有可供排查的 Pod。

输出节选

```text
PodScheduled  False  Unschedulable
Insufficient nvidia.com/gpu
```

A100 用量为 6 + 9 = 15，H100 为 2。17 卡已准入，其中 8 卡已绑定，另 9 卡属于未调度的 Pod。核对 `PodScheduled=False` 和调度消息。

**用 lab 对照 · 只读**

`trace ← Job UID` `gpu ← Node + Pod requests` 

```
lab trace train-large -n tenant-a
lab gpu
```{{exec}}

**验证**

```
lab check 9
```{{exec}}

**排查建议**

检查 PodScheduled，将单机可分配量与请求量对照。

---

查看完整清单（可选）

**Job · tenant-a train-large**

`cat /opt/kueue-labs/resources/train-large.yaml`{{exec}}
