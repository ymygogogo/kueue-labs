## 追踪恢复过程

释放 8 卡，观察等待任务的事件和 Pod 所在节点。

先核对 Stage 选择器。`simulation=gpu-job` 和 `action=complete` 必须同时匹配。运行中的 Pod 初始为 hold。命令只改现有 Pod，保留 Job 模板。KWOK 模拟 Succeeded，不执行 sleep。真实训练由进程退出、kubelet 上报状态。

**独立排障** · 备份 Job 突然排队。修改控制器之前，先查哪个实际标签和哪项命名空间策略？

**操作前核对**

```
kubectl get stages.kwok.x-k8s.io pod-complete -o jsonpath='{.spec.selector.matchLabels}{"\n"}'
kubectl get pods -n tenant-a -l batch.kubernetes.io/job-name=train-a-01 \
  -L labs.kueue.dev/simulation,labs.kueue.dev/action -o wide
```{{exec}}

**动手操作**

`lab job complete` · 输入 Job 名和命名空间。核对 UID、运行状态、虚拟节点和资源版本后修改现有模拟 Pod 的 action 标签，触发 KWOK 上报成功。

```
lab job complete train-a-01 -n tenant-a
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
kubectl get events -n tenant-a --sort-by=.metadata.creationTimestamp
```{{exec}}

**预期结果**

> 准入成功，暂停解除，Pod 为 Running，队列用量为 4。

Kueue 恢复 Job，Job 控制器创建 Pod，调度器执行绑定。事件可能过期，还要核对状态条件。

核对 Pod Succeeded → Job Complete → Workload Finished → 配额释放。Pod 可能很快消失，无需抓住标签瞬间。不要在生产集群批量修改 Pod 标签。

**用 lab 对照 · 只读**

`trace ← Job UID` 

```
lab trace train-default -n tenant-a
```{{exec}}

**验证**

```
lab check 8
```{{exec}}

**排查建议**

用 kubectl describe workloads -n tenant-a 复核条件。
