## A 队先用完 8 卡

A 队启动预训练，一次申请 8 张卡。先算一算团队和集群各剩多少。

先看 train-a-01 的关键字段。Job 标签 `kueue.x-k8s.io/queue-name: default` 指向本命名空间的 LQ。清单主动设置 `spec.suspend: true`，阻止 Job 提前创建 Pod。准入后 Kueue 恢复 Job。

`spec.template.metadata.labels` 会传给 Pod。`simulation=gpu-job` 标记模拟任务，`action=hold` 让已运行的 Pod 暂不匹配完成规则。nodeSelector 限定虚拟节点，容忍 fake 污点只解除这项排斥条件。

```yaml
requests: {cpu: "16", memory: 128Gi, nvidia.com/gpu: "8"}
```

**动手操作**

```
kubectl apply -f /opt/kueue-labs/resources/train-a-01.yaml
```{{exec}}

**核对请求与任务归属**

```
kubectl get job train-a-01 -n tenant-a -o json |
  jq '{suspend:.spec.suspend,requests:.spec.template.spec.containers[].resources.requests}'
kubectl get workloads.kueue.x-k8s.io -A
kubectl get pods -n tenant-a -o wide
```{{exec}}

**核对 GPU 预留和准入量**

```
kubectl describe localqueue.kueue.x-k8s.io default -n tenant-a
kubectl describe clusterqueue.kueue.x-k8s.io tenant-a-cq
```{{exec}}

**用 kubectl 观察**

用 Pod 上的 Job 名称标签动态找到实际节点，再读 Allocated resources。还没绑定时命令没有输出，可在验证后重新查询。

```
node=$(kubectl get pods -n tenant-a -l batch.kubernetes.io/job-name=train-a-01 \
  -o jsonpath='{.items[*].spec.nodeName}')
if [[ -n $node ]]; then
  kubectl describe node "$node" | sed -n '/Allocated resources:/,/Events:/p'
fi
```{{exec}}

**预期结果**

> train-a-01 为 Running，A 用 8/8，B 用 0/8，集群还剩 56 卡。

Pod 绑定到一台 A100 节点，另外三台仍有 24 张 A100。

输出节选

```text
Admitted Workloads: 1
gpu-a100 / nvidia.com/gpu
  Nominal Quota: 8
  Reservation Total: 8
  Usage Total: 8
```

`Admitted Workloads = 1` 表示一份申请。本例一个 PodSet 要 1 个 Pod，每个请求 8 卡。LQ 和 CQ 都能读到 GPU Total = 8。预留和准入记录了同一批卡，不能相加。实际 NODE 名称可能不同。 最后一条命令动态读取实际节点的 Allocated resources。Requests 反映申请量，不代表 GPU 的实际忙碌程度。

**用 lab 对照 · 只读**

`lab jobs` · GPU 汇总租户 Job 中单个 Pod 模板的容器请求。STATE 综合 Job 条件、suspend、Workload 原因和最新所属 Pod 的 phase。NODE 取 spec.nodeName。

`quota ← CQ status` `gpu ← Node + Pod requests` 

```
lab jobs
lab quota
lab gpu
```{{exec}}

**验证**

```
lab check 2
```{{exec}}

**排查建议**

用 `kubectl get pods -n tenant-a -o wide` 查 NODE。若为空，读 PodScheduled 和事件。

---

查看完整清单（可选）

**Job · tenant-a train-a-01**

`cat /opt/kueue-labs/resources/train-a-01.yaml`{{exec}}
