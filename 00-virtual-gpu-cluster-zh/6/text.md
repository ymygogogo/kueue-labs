## 原来排队的任务恢复了吗？

对照之前记下的 UID，等检查通过后再读两队的用量。

**核对请求与任务归属**

```
kubectl get job train-a-02 -n tenant-a -o custom-columns=UID:.metadata.uid,SUSPEND:.spec.suspend
kubectl get pods -n tenant-a -o wide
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

> UID 没变，suspended=false，两个团队各用 4/8。

原任务自动恢复，全程没有重新提交。控制器完成协调后，A 从占用 8 卡变为占用 4 卡。

两次观察间 A 可能直接从 8 变为 4。比较提交时保存的 UID。只在最后一步要求归零。

**用 lab 对照 · 只读**

`trace ← Job UID` `jobs ← Job UID` 

```
lab trace train-a-02 -n tenant-a
lab jobs
```{{exec}}

**验证**

```
lab check 6
```{{exec}}

**排查建议**

核对原 Job UID 与当前 Workload 的 owner，避免重建任务。
