## 归还两队的额度

结束两个剩余任务。先核对 RESERVED 和 USED，再看 GPU 汇总行。

**独立排障** · 复算每次提交后的节点余量。为什么 B 启动前和预训练结束后都可能剩 56 卡？

**操作前核对**

```
kubectl get stages.kwok.x-k8s.io pod-complete -o jsonpath='{.spec.selector.matchLabels}{"\n"}'
kubectl get pods -n tenant-a -l batch.kubernetes.io/job-name=train-a-02 \
  -L labs.kueue.dev/simulation,labs.kueue.dev/action -o wide
kubectl get pods -n tenant-b -l batch.kubernetes.io/job-name=train-b-01 \
  -L labs.kueue.dev/simulation,labs.kueue.dev/action -o wide
```{{exec}}

**动手操作**

```
lab job complete train-a-02 -n tenant-a
lab job complete train-b-01 -n tenant-b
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

> 三个任务全部完成，两队均为 0/8，集群空闲 64 卡。

已完成的记录仍可用于排障，已结束的 Pod 不再占用节点请求量。

**用 lab 对照 · 只读**

`lab summary` · 依次汇总 quota、jobs、workloads 和 gpu。每次请求时间不同，状态变化时请复查。

```
lab summary
```{{exec}}

**验证**

```
lab check 7
```{{exec}}

**排查建议**

用 `kubectl get jobs,workloads.kueue.x-k8s.io -A` 排查未结束的任务。
