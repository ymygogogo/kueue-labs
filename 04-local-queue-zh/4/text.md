## 提交等量请求

每队申请 4 卡，不指定型号。对照每个 Workload 的 Flavor 和 Pod 所在节点。

**动手操作**

```
kubectl apply -f /opt/kueue-labs/resources/train-a-02.yaml
kubectl apply -f /opt/kueue-labs/resources/train-b-01.yaml
```{{exec}}

**核对 GPU 预留和准入量**

```
kubectl get localqueues.kueue.x-k8s.io -A -o json | jq '
  .items[] | {ns:.metadata.namespace,queue:.metadata.name,
    cq:.spec.clusterQueue,usage:.status.flavorsUsage}'
```{{exec}}

**用 kubectl 观察**

```
kubectl get workloads.kueue.x-k8s.io -A -o json | jq '
  .items[] | {name:.metadata.name, queue:.spec.queueName,
    conditions:[.status.conditions[]? | {type,status,reason,message}],
    assignments:.status.admission.podSetAssignments}'
kubectl get jobs.batch -A --show-labels
kubectl get pods -A -l batch.kubernetes.io/job-name -o wide
kubectl get nodes \
  -o custom-columns='NODE:.metadata.name,GPU:.status.allocatable.nvidia\.com/gpu,MODEL:.metadata.labels.nvidia\.com/gpu\.product'
kubectl get clusterqueues.kueue.x-k8s.io -o json | jq -c '
  .items[] | .metadata.name as $cq |
  .status | {flavorsReservation,flavorsUsage} | to_entries[] |
  .key as $ledger | .value[]? | .name as $flavor |
  .resources[] | select(.name=="nvidia.com/gpu") |
  [$cq,$flavor,$ledger,.total]'
```{{exec}}

**预期结果**

> A 落到 A100，B 落到 H100，两队各用 4/8。

同名入口对应不同的集群队列，提供不同型号的资源。

沿 LQ 的 flavorsUsage 找 nvidia.com/gpu。A 应为 gpu-a100=4，B 为 gpu-h100=4。缺行时先查 Active，再 describe 入口。

**用 lab 对照 · 只读**

`lab workloads` · 按控制器 UID 关联租户 Job。ADMITTED 来自 Admitted 条件，REASON 取 QuotaReserved 的原因，FLAVOR 取首个 PodSet 的准入分配。

`lab jobs` · GPU 汇总租户 Job 中单个 Pod 模板的容器请求。STATE 综合 Job 条件、suspend、Workload 原因和最新所属 Pod 的 phase。NODE 取 spec.nodeName。

`lab quota` · 按 CQ、Flavor 和 nvidia.com/gpu 名称对齐。QUOTA 取 nominalQuota，RESERVED 和 USED 分别取 status.flavorsReservation 和 flavorsUsage 中的 total。FREE = QUOTA − RESERVED，N/A 表示尚未报告。

```
lab workloads
lab jobs
lab quota
```{{exec}}

**验证**

```
lab check 4
```{{exec}}

**排查建议**

核对两个 ClusterQueue 的 Flavor 列表。

---

查看完整清单（可选）

**Job · tenant-a train-a-02**

`cat /opt/kueue-labs/resources/train-a-02.yaml`{{exec}}

**Job · tenant-b train-b-01**

`cat /opt/kueue-labs/resources/train-b-01.yaml`{{exec}}
