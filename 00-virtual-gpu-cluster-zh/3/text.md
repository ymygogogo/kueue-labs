## 还剩 56 卡，为什么没有第二个 Pod？

先预测第二份四卡请求会增加预留吗？记下 UID，在 describe 中用 Owner References 找到属于 train-a-02 的申请。

**动手操作**

`lab remember` · 按名称和命名空间将 Job UID 写入实验目录。同名重建后 UID 改变，后续检查会失败。

```
kubectl apply -f /opt/kueue-labs/resources/train-a-02.yaml
lab remember train-a-02 -n tenant-a
```{{exec}}

**用 kubectl 观察**

```
kubectl get job train-a-02 -n tenant-a -o custom-columns=UID:.metadata.uid,SUSPEND:.spec.suspend
kubectl describe workloads.kueue.x-k8s.io -n tenant-a
kubectl get pods -n tenant-a -l batch.kubernetes.io/job-name=train-a-02 -o wide
```{{exec}}

**预期结果**

> suspended=true，原因 WaitingForQuota，pod 显示横线。A 仍用 8/8。

4 卡请求超过剩余的 0 卡。Kueue 让 Job 继续暂停，调度器还没收到 Pod。

输出节选

```text
Type: QuotaReserved
Status: False
Reason: WaitingForQuota
```

按 Job UID 查 Workload。`QuotaReserved=False` 解释等待原因。没有所属 Pod，调度器就无从调度。核对 CQ 仍预留 8 卡，排队请求没有把它变成 12。

**用 lab 对照 · 只读**

`lab trace` · 输入 Job 名和 -n 命名空间。按 Job UID 关联 Workload 和最新所属 Pod，显示暂停、预留原因、准入、型号和节点。横线表示无值，末尾附队列汇总。多 Pod 作业需查看全部副本。

```
lab trace train-a-02 -n tenant-a
```{{exec}}

**验证**

```
lab check 3
```{{exec}}

**排查建议**

运行 kubectl describe workloads -n tenant-a 检查 QuotaReserved。

---

查看完整清单（可选）

**Job · tenant-a train-a-02**

`cat /opt/kueue-labs/resources/train-a-02.yaml`{{exec}}
