## 只结束 A 的第一个任务

只让 train-a-01 模拟成功退出。不要修改两个四卡任务。

先核对 Stage 选择器。`simulation=gpu-job` 和 `action=complete` 必须同时匹配。运行中的 Pod 初始为 hold。命令只改现有 Pod，保留 Job 模板。KWOK 模拟 Succeeded，不执行 sleep。真实训练由进程退出、kubelet 上报状态。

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
```{{exec}}

**预期结果**

> train-a-01 已完成，对应 Workload 的 Finished=True。

KWOK 上报 Pod 成功，Job 控制器记录完成，Kueue 可以立刻重新分配额度。

核对 Pod Succeeded → Job Complete → Workload Finished → 配额释放。Pod 可能很快消失，无需抓住标签瞬间。不要在生产集群批量修改 Pod 标签。

**验证**

```
lab check 5
```{{exec}}

**排查建议**

对照 `kubectl describe stages.kwok.x-k8s.io pod-complete` 的两项标签。Pod 已消失时看 Job 条件。
