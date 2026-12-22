## 提交四卡实验

现在会立即出现 Pod 吗？把 Job UID 记录到本地，稍后对比。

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

> suspended 为 true，原因是 WaitingForQuota，pod 显示短横线。

Job 暂停时不会创建新 Pod，调度器还没有收到请求。

核对 Job 标签、Workload 队列名和 QuotaReserved 原因。暂停等待时，所属 Pod 列表应为空。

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

确认 train-a-01 仍占用八卡。

---

查看完整清单（可选）

**Job · tenant-a train-a-02**

`cat /opt/kueue-labs/resources/train-a-02.yaml`{{exec}}
