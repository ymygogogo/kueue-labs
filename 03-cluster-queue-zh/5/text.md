## 确定是哪种资源不足

汇总两个请求。逐项比较 CPU、内存和 GPU 的需求与额度。

**核对请求与任务归属**

```
kubectl get jobs -n tenant-a -o json | jq '.items[].spec.template.spec.containers[].resources.requests'
```{{exec}}

**用 kubectl 观察**

```
kubectl get clusterqueue tenant-a-cq -o json | jq '.status | {flavorsReservation,flavorsUsage}'
kubectl get clusterqueues.kueue.x-k8s.io tenant-a-cq -o json | jq .spec.resourceGroups
```{{exec}}

**预期结果**

> 20 CPU 小于 128，160 GiB 小于 1 TiB，只有 GPU 的 10 超过 8。

只有 GPU 成为瓶颈。预留仍为 6，说明等待中的请求未计入。

| 资源 | 需求 | 额度 |
|---|---|---|
| CPU | 12 + 8 = 20 | 128 |
| 内存 | 96 + 64 = 160 Gi | 1 Ti |
| GPU | 6 + 4 = 10 | 8 |

进阶查询按 Flavor 和资源名称关联。BR、BU 分别显示预留和准入中的借入量。N/A 表示未报告。整数 GPU 算法不能直接解析 CPU 的 m 或内存的 Gi。

**进阶 · 自己复算**

```
kubectl get clusterqueues.kueue.x-k8s.io -o json | jq -r '
  def gpu($rows;$flavor):
    first($rows[]? | select(.name==$flavor) | .resources[]?
      | select(.name=="nvidia.com/gpu")) // {};
  (["CQ","FLAVOR","QUOTA","RESERVED","USED","FREE","BR","BU"],
   (.items[] as $q | $q.spec.resourceGroups[].flavors[] as $f |
    $f.resources[] | select(.name=="nvidia.com/gpu") |
    (.nominalQuota|tonumber) as $n |
    gpu($q.status.flavorsReservation;$f.name) as $r |
    gpu($q.status.flavorsUsage;$f.name) as $u |
    [$q.metadata.name,$f.name,$n,$r.total,$u.total,
     (if $r.total!=null then $n-($r.total|tonumber) else "N/A" end),
     $r.borrowed,$u.borrowed] | map(. // "N/A"))) | @tsv'
```{{exec}}

**验证**

```
lab check 5
```{{exec}}

**排查建议**

逐项对照 requests 与 nominalQuota。
