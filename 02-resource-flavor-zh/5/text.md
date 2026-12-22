## 指定型号运行

两个任务各申请两卡，只改变型号选择器。对照分配的 Flavor 与实际节点。

**动手操作**

```
kubectl apply -f /opt/kueue-labs/resources/train-a100.yaml
kubectl apply -f /opt/kueue-labs/resources/train-h100.yaml
```{{exec}}

**核对请求与任务归属**

```
kubectl get jobs -n tenant-a -o json | jq '.items[]|{name:.metadata.name,selector:.spec.template.spec.nodeSelector}'
kubectl get workloads.kueue.x-k8s.io -A -o json | jq '
  .items[] | {name:.metadata.name, queue:.spec.queueName,
    conditions:[.status.conditions[]? | {type,status,reason,message}],
    assignments:.status.admission.podSetAssignments}'
kubectl get pods -A -l batch.kubernetes.io/job-name -o wide
kubectl get nodes \
  -o custom-columns='NODE:.metadata.name,GPU:.status.allocatable.nvidia\.com/gpu,MODEL:.metadata.labels.nvidia\.com/gpu\.product'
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

> 两个任务分别落到 A100 和 H100，各占 2 卡。

Pod 的型号选择器在预留前排除了另一种卡。

用提交时的 nodeSelector 对照 `status.admission.podSetAssignments[].flavors`，再按 Pod 的 NODE 回查产品标签。每种型号各占 2 卡。

**用 lab 对照 · 只读**

`lab workloads` · 按控制器 UID 关联租户 Job。ADMITTED 来自 Admitted 条件，REASON 取 QuotaReserved 的原因，FLAVOR 取首个 PodSet 的准入分配。

`lab jobs` · GPU 汇总租户 Job 中单个 Pod 模板的容器请求。STATE 综合 Job 条件、suspend、Workload 原因和最新所属 Pod 的 phase。NODE 取 spec.nodeName。

`quota ← CQ status` 

```
lab workloads
lab jobs
lab quota
```{{exec}}

**验证**

```
lab check 5
```{{exec}}

**排查建议**

用 `kubectl get resourceflavor gpu-h100 -o yaml` 对照 Job 选择器与 Workload 分配结果。

---

查看完整清单（可选）

**Job · tenant-a train-a100**

`cat /opt/kueue-labs/resources/train-a100.yaml`{{exec}}

**Job · tenant-a train-h100**

`cat /opt/kueue-labs/resources/train-h100.yaml`{{exec}}
