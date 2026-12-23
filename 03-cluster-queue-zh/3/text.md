## 临时扩容，归还后恢复原额度

变更窗口只允许调整 GPU，无需重建 Job。先记下 UID，每次变更后等待统计稳定再继续。

### 只改 GPU 上限

先读原 UID 和待应用清单。确认 CPU、内存未变，GPU 从 8 变为 16。

`lab capture` · 等待指定状态并在本地记录队列和任务标识，供页末验收。超时请停下排查，不会改动集群。

```
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
cat /opt/kueue-labs/resources/team-a-expanded.yaml
kubectl apply -f /opt/kueue-labs/resources/team-a-expanded.yaml
kubectl wait -n tenant-a --for=jsonpath='{.status.active}'=1 job/train-a-02 --timeout=90s
lab capture expanded
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
kubectl get pods -n tenant-a -o wide
kubectl get clusterqueue tenant-a-cq -o json |
  jq '.status | {pendingWorkloads,admittedWorkloads,flavorsReservation,flavorsUsage}'
```{{exec}}

**预期字段示意（节选）**

```text
JOB          UID       SUSPEND
train-a-02   <uid-2>   false
train-six    <uid-1>   false
```

相同 UID 的 suspend 变为 false，两个 Pod 各有 NODE。总用量 10，剩 6。Kueue 重新评估了等待请求，节点数没变。

### 模拟预训练退出

只结束 train-six。观察先完成任务再释放额度的过程。

`lab job complete` · 输入 Job 名和命名空间。核对 UID、运行状态、虚拟节点和资源版本后修改现有模拟 Pod 的 action 标签，触发 KWOK 上报成功。

```
lab job complete train-six -n tenant-a
kubectl wait -n tenant-a --for=condition=Complete job/train-six --timeout=90s
lab capture released
kubectl get workloads.kueue.x-k8s.io -n tenant-a
kubectl get clusterqueue tenant-a-cq -o json |
  jq '.status | {pendingWorkloads,admittedWorkloads,flavorsReservation,flavorsUsage}'
```{{exec}}

额度仍为 16，预留和使用降至 4，可再申请 12。

### 恢复常规预算

确认当前四卡请求可以放入原预算，重新应用第一份清单。

```
kubectl apply -f /opt/kueue-labs/resources/team-a-clusterqueue.yaml
kubectl describe clusterqueue tenant-a-cq
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
```{{exec}}

确认 nominalQuota=8，当前总量 4，微调 UID 保持不变。

|阶段|配额|已准入|剩余|
|---|---:|---:|---:|
|初始|8|0|8|
|预训练|8|6|2|
|微调等待|8|6|2|
|扩容|16|10|6|
|预训练结束|16|4|12|
|回调|8|4|4|

**预期结果**

> 八卡预算恢复，原微调任务使用 4 卡，剩余 4 卡。

本例缩容时用量低于新上限。不能据此推断超额缩容一定触发抢占。

**排查建议**

若仍等待，检查两个任务的请求总和、Flavor 和等待原因。
