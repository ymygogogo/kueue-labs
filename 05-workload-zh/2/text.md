## 占满八卡额度

先让预训练持续运行，为研究员的小实验制造排队条件。

**动手操作**

```
kubectl apply -f /opt/kueue-labs/resources/train-a-01.yaml
```{{exec}}

**用 kubectl 观察**

```
kubectl get jobs.batch -A --show-labels
kubectl get workloads.kueue.x-k8s.io -A
kubectl get pods -A -l batch.kubernetes.io/job-name -o wide
kubectl get clusterqueues.kueue.x-k8s.io -o json | jq -c '
  .items[] | .metadata.name as $cq |
  .status | {flavorsReservation,flavorsUsage} | to_entries[] |
  .key as $ledger | .value[]? | .name as $flavor |
  .resources[] | select(.name=="nvidia.com/gpu") |
  [$cq,$flavor,$ledger,.total]'
```{{exec}}

**预期结果**

> USED 升至 8，FREE 降至 0。

KWOK 让模拟 Pod 保持运行，直到你触发完成。

**用 lab 对照 · 只读**

`lab jobs` · GPU 汇总租户 Job 中单个 Pod 模板的容器请求。STATE 综合 Job 条件、suspend、Workload 原因和最新所属 Pod 的 phase。NODE 取 spec.nodeName。

`quota ← CQ status` 

```
lab quota
lab jobs
```{{exec}}

**验证**

```
lab check 2
```{{exec}}

**排查建议**

执行 `kubectl describe job train-a-01 -n tenant-a`，检查事件和暂停状态。

---

查看完整清单（可选）

**Job · tenant-a train-a-01**

`cat /opt/kueue-labs/resources/train-a-01.yaml`{{exec}}
