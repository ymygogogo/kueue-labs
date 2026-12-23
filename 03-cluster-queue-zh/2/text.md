## 四卡微调为什么没启动？

研发反馈预训练启动后，四卡微调连 Pod 都没有。先判断请求卡在哪一层，再决定是否扩容。

### 先建立可重复的现场

先让六卡任务创建活动 Pod，再提交微调，防止两个任务抢先后。

`lab remember` · 按名称和命名空间将 Job UID 写入实验目录。同名重建后 UID 改变，后续检查会失败。

```
kubectl apply -f /opt/kueue-labs/resources/train-six.yaml
kubectl wait -n tenant-a --for=jsonpath='{.status.active}'=1 job/train-six --timeout=90s
kubectl apply -f /opt/kueue-labs/resources/train-a-02.yaml
lab remember train-a-02 -n tenant-a
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
```{{exec}}

train-six 应为 false，train-a-02 为 true。记录后者 UID。暂停的 Job 不会继续创建新 Pod。

### 排除节点调度问题

查看微调的事件、Pod 以及两个 Workload。

```
kubectl describe job train-a-02 -n tenant-a
kubectl get pods -n tenant-a -l batch.kubernetes.io/job-name=train-a-02
kubectl get workloads.kueue.x-k8s.io -n tenant-a
kubectl get workloads.kueue.x-k8s.io -n tenant-a -o json | jq '.items[] |
  {owner:.metadata.ownerReferences[0].name,queue:.spec.queueName,
   conditions:[.status.conditions[]? | {type,status,reason,message}]}'
```{{exec}}

**预期字段示意（节选）**

```text
owner: train-a-02
  type: QuotaReserved
  status: False
  reason: WaitingForQuota
  ... gpu-a100, 2 more needed
```

Pod 列表为空。按 owner 找 train-a-02，定位 QuotaReserved=False、WaitingForQuota。此时调度器还没有收到该 Pod。

### 逐项计算短缺

读取两个单容器的 requests，再从队列的 spec 和 status 取额度和预留。用 nominalQuota 减预留计算本例可用量。

```
kubectl get jobs -n tenant-a -o json | jq '.items[] |
  {name:.metadata.name,request:.spec.template.spec.containers[0].resources.requests}'
kubectl describe clusterqueue tenant-a-cq
kubectl get clusterqueue tenant-a-cq -o json |
  jq '.status | {pendingWorkloads,admittedWorkloads,flavorsReservation,flavorsUsage}'
kubectl get events -n tenant-a --sort-by=.metadata.creationTimestamp | tail -12
```{{exec}}

|资源|额度|已占|剩余|新请求|
|---|---:|---:|---:|---:|
|CPU|128|12|116|8|
|GiB|1024|96|928|64|
|GPU|8|6|2|4|

flavorsReservation 记录已承诺资源，flavorsUsage 记录已准入需求。两者都为 6 卡，不能相加。事件可能过期，当前 Conditions 优先。

### 可选进阶 · 跨队列复算

手算后可直接跳过。下面的 jq 按队列、型号展开配置，gpu 函数只取对应型号的 GPU 行，再用额度减预留。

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

本例 QUOTA / RESERVED / USED / FREE 为 8 / 6 / 6 / 2。BR、BU 分别是两份统计中已含的借入量。N/A 表示未上报。

**预期结果**

> 预训练占 6 卡，微调等待，池内剩 2 卡。

这份单 Pod 申请必须完整预留。排队不会提前消耗余下两卡。

**排查建议**

若没有关联 Workload，先查 Job 的 queue-name，再检查 LocalQueue 和控制器。

**可选捷径** · `lab quota` 按队列和 Flavor 汇总上述两份状态，FREE 使用预留计算。
