## 不用重提，任务能恢复吗？

为 A 腾出八卡，确认 B 继续运行。交班前归还两队额度。

### 释放占用并跟踪恢复

先记住四卡任务的 UID。只模拟八卡任务结束，等待四卡 Job 创建活动 Pod。

`lab job complete` · 输入 Job 名和命名空间。核对 UID、运行状态、虚拟节点和资源版本后修改现有模拟 Pod 的 action 标签，触发 KWOK 上报成功。

```
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
lab job complete train-a-01 -n tenant-a
kubectl wait -n tenant-a --for=condition=Complete job/train-a-01 --timeout=90s
kubectl wait -n tenant-a --for=jsonpath='{.status.active}'=1 job/train-a-02 --timeout=90s
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
```{{exec}}

train-a-01 Complete，train-a-02 的 UID 未变，suspend 从 true 变为 false。

### 确认 B 未中断

等待两个四卡任务都绑定节点，再确认两池用量。

`lab capture` · 等待指定状态并在本地记录队列和任务标识，供页末验收。超时请停下排查，不会改动集群。

```
lab capture resumed
kubectl get pods -A -l batch.kubernetes.io/job-name -o wide
kubectl get clusterqueues -o json | jq ' .items[].status.flavorsUsage'
```{{exec}}

两个运行中的 Pod 各占 4，原来排队的请求自动获得额度。

### 交班前清场

逐个结束剩余任务，读回完成数和队列状态。

```
lab job complete train-a-02 -n tenant-a
kubectl wait -n tenant-a --for=condition=Complete job/train-a-02 --timeout=90s
lab job complete train-b-01 -n tenant-b
kubectl wait -n tenant-b --for=condition=Complete job/train-b-01 --timeout=90s
kubectl get jobs -A
kubectl get clusterqueues -o json | jq ' .items[].status.flavorsReservation'
```{{exec}}

**预期字段示意（节选）**

```text
tenant-a-cq  gpu-a100  total=0
tenant-b-cq  gpu-a100  total=0
```

两队 GPU 预留都回到 0。节点 allocatable 仍为每台 8 卡。

**预期结果**

> 三个 Job 完成，两队使用量归零，64 卡全部归还。

任务完成后 API 对象仍可保留。判断占用应读队列状态和未结束的 Pod。

**排查建议**

未恢复时查看 train-a-02 的 QuotaReserved 和 Admitted。
