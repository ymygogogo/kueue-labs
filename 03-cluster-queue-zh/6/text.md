## 只将 GPU 配额调高到十六

只把 GPU 的 nominalQuota 从 8 改到 16，保留两个原任务。

**动手操作**

```
kubectl apply -f /opt/kueue-labs/resources/team-a-expanded.yaml
```{{exec}}

**核对请求与任务归属**

```
kubectl get job train-a-02 -n tenant-a -o custom-columns=UID:.metadata.uid,SUSPEND:.spec.suspend
```{{exec}}

**用 kubectl 观察**

```
kubectl get clusterqueues.kueue.x-k8s.io -o json | jq -c '
  .items[] | .metadata.name as $cq |
  .status | {flavorsReservation,flavorsUsage} | to_entries[] |
  .key as $ledger | .value[]? | .name as $flavor |
  .resources[] | select(.name=="nvidia.com/gpu") |
  [$cq,$flavor,$ledger,.total]'
kubectl get pods -A -l batch.kubernetes.io/job-name -o wide
```{{exec}}

**预期结果**

> 两个任务都在运行，已用 10，剩余 6，原任务 UID 不变。

队列更新后，Kueue 重新评估等待中的 Workload。

核对 `spec.cohortName`，本课队列没有共享组。10 在新的 16 卡额度之内，这次是扩额。

**用 lab 对照 · 只读**

`quota ← CQ status` `jobs ← Job UID` `trace ← Job UID` 

```
lab quota
lab jobs
lab trace train-a-02 -n tenant-a
```{{exec}}

**验证**

```
lab check 6
```{{exec}}

**排查建议**

检查当前 ClusterQueue 和第二个任务 UID。

---

查看完整清单（可选）

**ClusterQueue ·  tenant-a-cq**

`cat /opt/kueue-labs/resources/team-a-expanded.yaml`{{exec}}
