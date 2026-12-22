## 只修复标签，保留原任务

恢复 B 的标签，核对等待任务的 UID 及两队的用量变化。

**动手操作**

```
kubectl label ns tenant-b labs.kueue.dev/tenant=tenant-b --overwrite
```{{exec}}

**用 kubectl 观察**

```
kubectl get localqueues.kueue.x-k8s.io -A -o json | jq '
  .items[] | {ns:.metadata.namespace,queue:.metadata.name,
    cq:.spec.clusterQueue,usage:.status.flavorsUsage}'
kubectl get clusterqueues.kueue.x-k8s.io -o json | jq -c '
  .items[] | .metadata.name as $cq |
  .status | {flavorsReservation,flavorsUsage} | to_entries[] |
  .key as $ledger | .value[]? | .name as $flavor |
  .resources[] | select(.name=="nvidia.com/gpu") |
  [$cq,$flavor,$ledger,.total]'
kubectl get jobs.batch -A --show-labels
kubectl get workloads.kueue.x-k8s.io -A
kubectl get pods -A -l batch.kubernetes.io/job-name -o wide
```{{exec}}

**预期结果**

> 原任务在 H100 启动。B 占 5/8，A 仍占 4/8。

命名空间重新匹配后，Kueue 可以准入原来等待的请求。

比较已保存的 UID 和两份 LQ 用量。B 从 4 升至 5，同时核对 B 的第一个 Pod 仍在运行。

**用 lab 对照 · 只读**

`trace ← Job UID` `jobs ← Job UID` 

```
lab trace train-b-02 -n tenant-b
lab jobs
```{{exec}}

**验证**

```
lab check 8
```{{exec}}

**排查建议**

核对原 UID 和实时标签。
