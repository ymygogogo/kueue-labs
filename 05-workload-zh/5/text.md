## 查看预留失败原因

先停在这里，只用 kubectl 和 jq 试一次，再看下方参考命令。

**独立排障** · 按 UID 找到等待的 Job 和对应 Workload。它要几卡？走哪个 LQ 和 CQ？谁占满预算？为何没有 Pod？预测结束谁能让它恢复。

**从命名空间找到队列入口**

```
kubectl get localqueues.kueue.x-k8s.io -A -o wide
```{{exec}}

**核对请求与任务归属**

```
uid=$(kubectl get job train-a-02 -n tenant-a -o jsonpath='{.metadata.uid}')
echo "$uid"
kubectl get workloads.kueue.x-k8s.io -n tenant-a -o json |
  jq --arg uid "$uid" '
    .items[] | select(any(.metadata.ownerReferences[]?;
      .controller and .kind=="Job" and .uid==$uid)) |
    {name:.metadata.name,queue:.spec.queueName,
     sets:[.spec.podSets[]|{name,count,
       requests:.template.spec.containers[].resources.requests}],
     conditions:.status.conditions,admission:.status.admission}'
kubectl get pods -n tenant-a -l "batch.kubernetes.io/controller-uid=$uid" -o wide
```{{exec}}

**用 kubectl 观察**

```
kubectl get clusterqueues.kueue.x-k8s.io -o json | jq -c '
  .items[] | .metadata.name as $cq |
  .status | {flavorsReservation,flavorsUsage} | to_entries[] |
  .key as $ledger | .value[]? | .name as $flavor |
  .resources[] | select(.name=="nvidia.com/gpu") |
  [$cq,$flavor,$ledger,.total]'
kubectl get jobs -n tenant-a -o json |
  jq '.items[] | {job:.metadata.name,suspend:.spec.suspend,
    requests:.spec.template.spec.containers[].resources.requests}'
kubectl get events -n tenant-a --sort-by=.metadata.creationTimestamp
```{{exec}}

**预期结果**

> QuotaReserved 为 False。等待的四卡申请没有让 USED 超过 8。

Conditions 反映当前状态，事件可能过期或合并。

沿 train-a-02 → default → tenant-a-cq 查账。唯一的 PodSet 申请四卡。train-a-01 占满八卡，第二单暂停且无 Pod。下一步结束 train-a-01。

**用 lab 对照 · 只读**

`lab workloads` · 按控制器 UID 关联租户 Job。ADMITTED 来自 Admitted 条件，REASON 取 QuotaReserved 的原因，FLAVOR 取首个 PodSet 的准入分配。

`quota ← CQ status` 

```
lab workloads
lab quota
```{{exec}}

**验证**

```
lab check 5
```{{exec}}

**排查建议**

执行 kubectl describe workload -n tenant-a 查看条件。
