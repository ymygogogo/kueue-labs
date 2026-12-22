## 核对两份用量

结束实验，对比节点请求和队列账单。

**操作前核对**

```
kubectl get stages.kwok.x-k8s.io pod-complete -o jsonpath='{.spec.selector.matchLabels}{"\n"}'
kubectl get pods -n tenant-a -l batch.kubernetes.io/job-name=train-a-02 \
  -L labs.kueue.dev/simulation,labs.kueue.dev/action -o wide
```{{exec}}

**动手操作**

```
lab job complete train-a-02 -n tenant-a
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
kubectl get pods -A -o json | jq -r '
  .items[] | select(.spec.nodeName and
    .status.phase!="Succeeded" and .status.phase!="Failed") |
  . as $p | .spec.containers[] |
  .resources.requests["nvidia.com/gpu"] // empty |
  [$p.metadata.name,$p.spec.nodeName,.] | @tsv'
```{{exec}}

**预期结果**

> 两个任务都已完成，USED 与 RESERVED 归零，64 张模拟卡全部空闲。

已完成的 Workload 可保留供审计，同时释放配额。

**用 lab 对照 · 只读**

`lab summary` · 依次汇总 quota、jobs、workloads 和 gpu。每次请求时间不同，状态变化时请复查。

```
lab summary
```{{exec}}

**验证**

```
lab check 10
```{{exec}}

**排查建议**

执行 `kubectl get jobs -A`，先把剩余用量与活跃 Workload 对照，再判断是否发生泄漏。
