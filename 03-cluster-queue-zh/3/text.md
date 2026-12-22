## 先申请六卡

提交六卡任务，在准入后读取 RESERVED、USED 和 FREE。

**动手操作**

```
kubectl apply -f /opt/kueue-labs/resources/train-six.yaml
```{{exec}}

**核对请求与任务归属**

```
kubectl get jobs.batch -A --show-labels
kubectl get workloads.kueue.x-k8s.io -A
kubectl get pods -A -l batch.kubernetes.io/job-name -o wide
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

> 预留 6，已用 6，剩余 2。

预留记录已承诺额度，使用量记录已准入需求。当前任务运行后两者一致。

输出节选

```text
gpu-a100   nvidia.com/gpu
Quota  Reserved  Used  Free
8      6         6     2
```

在两份状态列表中分别找 GPU Total = 6。两列有重叠，只需扣一次预留，8 − 6 = 2。

**用 lab 对照 · 只读**

`lab jobs` · GPU 汇总租户 Job 中单个 Pod 模板的容器请求。STATE 综合 Job 条件、suspend、Workload 原因和最新所属 Pod 的 phase。NODE 取 spec.nodeName。

`quota ← CQ status` 

```
lab quota
lab jobs
```{{exec}}

**验证**

```
lab check 3
```{{exec}}

**排查建议**

在 `kubectl describe workloads.kueue.x-k8s.io -n tenant-a` 中找到 train-six，检查 resourceUsage。

---

查看完整清单（可选）

**Job · tenant-a train-six**

`cat /opt/kueue-labs/resources/train-six.yaml`{{exec}}
