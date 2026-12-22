## 验证四卡获准

核对原 UID 和两个条件。状态变化可能很快，不一定能看到中间态。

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
     conditions:[.status.conditions[]? | {type,status,reason}],
     admission:.status.admission}'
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
```{{exec}}

**预期结果**

> UID 未变，reserved 和 admitted 均为 True，USED 为 4。

没有额外 AdmissionCheck 时，预留成功后可直接准入。

输出节选

```text
QuotaReserved  True
Admitted       True
clusterQueue   tenant-a-cq
```

如果 QuotaReserved=True 而 Admitted 尚未为 True，先查 status.admissionChecks 和拓扑要求，再考虑节点事件。

**用 lab 对照 · 只读**

`trace ← Job UID` `quota ← CQ status` 

```
lab trace train-a-02 -n tenant-a
lab quota
```{{exec}}

**验证**

```
lab check 7
```{{exec}}

**排查建议**

确认首个 Workload 已结束。
