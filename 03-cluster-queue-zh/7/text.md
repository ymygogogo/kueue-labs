## 归还六卡

只结束较大的任务，比较配额和实际用量。

先核对 Stage 选择器。`simulation=gpu-job` 和 `action=complete` 必须同时匹配。运行中的 Pod 初始为 hold。命令只改现有 Pod，保留 Job 模板。KWOK 模拟 Succeeded，不执行 sleep。真实训练由进程退出、kubelet 上报状态。

**操作前核对**

```
kubectl get stages.kwok.x-k8s.io pod-complete -o jsonpath='{.spec.selector.matchLabels}{"\n"}'
kubectl get pods -n tenant-a -l batch.kubernetes.io/job-name=train-six \
  -L labs.kueue.dev/simulation,labs.kueue.dev/action -o wide
```{{exec}}

**动手操作**

`lab job complete` · 输入 Job 名和命名空间。核对 UID、运行状态、虚拟节点和资源版本后修改现有模拟 Pod 的 action 标签，触发 KWOK 上报成功。

```
lab job complete train-six -n tenant-a
```{{exec}}

**核对 GPU 预留和准入量**

```
kubectl get clusterqueues.kueue.x-k8s.io -o json | jq -c '
  .items[] | .metadata.name as $cq |
  .status | {flavorsReservation,flavorsUsage} | to_entries[] |
  .key as $ledger | .value[]? | .name as $flavor |
  .resources[] | select(.name=="nvidia.com/gpu") |
  [$cq,$flavor,$ledger,.total]'
```{{exec}}

**用 kubectl 观察**

```
kubectl get jobs.batch -A --show-labels
kubectl get workloads.kueue.x-k8s.io -A
kubectl get pods -A -l batch.kubernetes.io/job-name -o wide
```{{exec}}

**预期结果**

> 总额度 16，已用 4，剩余 12。

完成任务释放预留，配置的名义配额保持不变。

核对 Pod Succeeded → Job Complete → Workload Finished → 配额释放。Pod 可能很快消失，无需抓住标签瞬间。不要在生产集群批量修改 Pod 标签。

**用 lab 对照 · 只读**

`quota ← CQ status` `jobs ← Job UID` 

```
lab quota
lab jobs
```{{exec}}

**验证**

```
lab check 7
```{{exec}}

**排查建议**

检查六卡 Workload 的 Finished。
