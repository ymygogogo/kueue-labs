## 用明确指定的队列占满配额

A 队明确指定 queue-name=default，申请 8 卡。找出 Workload、准入结果和绑定节点。

**动手操作**

```
kubectl apply -f /opt/kueue-labs/resources/train-a-01.yaml
```{{exec}}

**核对请求与任务归属**

```
kubectl get nodes \
  -o custom-columns='NODE:.metadata.name,GPU:.status.allocatable.nvidia\.com/gpu,MODEL:.metadata.labels.nvidia\.com/gpu\.product'
kubectl get pods -A -o json | jq -r '
  .items[] | select(.spec.nodeName and
    .status.phase!="Succeeded" and .status.phase!="Failed") |
  . as $p | .spec.containers[] |
  .resources.requests["nvidia.com/gpu"] // empty |
  [$p.metadata.name,$p.spec.nodeName,.] | @tsv'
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

> A 使用 8/8，节点累计已绑定 12 卡。

多出的 4 卡来自 B 的普通任务。排查容量要同时看节点请求和队列用量。

**用 lab 对照 · 只读**

`lab gpu` · 按虚拟节点统计。TOTAL 取 allocatable，REQUESTED 汇总已绑定且未结束的 Pod 普通容器 GPU 请求。FREE 是两者之差，无法衡量 GPU 实际利用率。

`trace ← Job UID` 

```
lab trace train-a-01 -n tenant-a
lab gpu
```{{exec}}

**验证**

```
lab check 6
```{{exec}}

**排查建议**

用 `kubectl get jobs -A --show-labels` 排查绕过队列的任务。

---

查看完整清单（可选）

**Job · tenant-a train-a-01**

`cat /opt/kueue-labs/resources/train-a-01.yaml`{{exec}}
