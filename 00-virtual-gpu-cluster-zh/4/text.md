## 同样申请 4 卡，换成 B 队

换到 B 队的 default 入口提交相同请求。A 队更早提交的任务会挡住它吗？

**动手操作**

```
kubectl apply -f /opt/kueue-labs/resources/train-b-01.yaml
```{{exec}}

**查看准入条件与分配结果**

```
kubectl get workloads.kueue.x-k8s.io -A -o json | jq '
  .items[] | {name:.metadata.name, queue:.spec.queueName,
    conditions:[.status.conditions[]? | {type,status,reason,message}],
    assignments:.status.admission.podSetAssignments}'
```{{exec}}

**用 kubectl 观察**

```
kubectl get pods -A -o json | jq -r '
  .items[] | select(.spec.nodeName and
    .status.phase!="Succeeded" and .status.phase!="Failed") |
  . as $p | .spec.containers[] |
  .resources.requests["nvidia.com/gpu"] // empty |
  [$p.metadata.name,$p.spec.nodeName,.] | @tsv'
kubectl get clusterqueues.kueue.x-k8s.io -o json | jq -c '
  .items[] | .metadata.name as $cq |
  .status | {flavorsReservation,flavorsUsage} | to_entries[] |
  .key as $ledger | .value[]? | .name as $flavor |
  .resources[] | select(.name=="nvidia.com/gpu") |
  [$cq,$flavor,$ledger,.total]'
```{{exec}}

**预期结果**

> A 的第二个任务仍为 Queued，B 的任务 Running，使用 4/8。

两个 ClusterQueue 独立核算。两队使用相同型号，结果差异来自各自剩余的预算。

两队都申请 A100。B 使用自身额度，节点已绑定 12 卡，剩余 52 卡。这个结果不需要借用或优先级就能解释。

**用 lab 对照 · 只读**

`lab workloads` · 按控制器 UID 关联租户 Job。ADMITTED 来自 Admitted 条件，REASON 取 QuotaReserved 的原因，FLAVOR 取首个 PodSet 的准入分配。

`jobs ← Job UID` `quota ← CQ status` 

```
lab jobs
lab quota
lab workloads
```{{exec}}

**验证**

```
lab check 4
```{{exec}}

**排查建议**

用 `kubectl get localqueues.kueue.x-k8s.io -A` 确认两个入口指向不同 CQ。

---

查看完整清单（可选）

**Job · tenant-b train-b-01**

`cat /opt/kueue-labs/resources/train-b-01.yaml`{{exec}}
