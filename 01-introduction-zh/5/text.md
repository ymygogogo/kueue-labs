## 没有默认队列时会怎样？

向 B 提交未写队列标签的四卡 Job。按 UID 查找对应的 Pod 和 Workload。

**动手操作**

```
kubectl apply -f /opt/kueue-labs/resources/train-plain.yaml
```{{exec}}

**查看准入条件与分配结果**

```
kubectl get job train-plain -n tenant-b -o json |
  jq '{uid:.metadata.uid,labels:.metadata.labels,suspend:.spec.suspend}'
kubectl get workloads.kueue.x-k8s.io -n tenant-b -o json |
  jq '.items[] | {job:[.metadata.ownerReferences[]? | select(.controller) | .name],
    queue:.spec.queueName,
    conditions:[.status.conditions[]? |
      select(.type=="QuotaReserved" or .type=="Admitted") |
      {type,status,reason,message}],
    flavor:[.status.admission.podSetAssignments[]?.flavors]}'
```{{exec}}

**用 kubectl 观察**

```
kubectl get pods -n tenant-b -l batch.kubernetes.io/job-name=train-plain -o wide
```{{exec}}

**预期结果**

> Pod 为 Running，没有对应 Workload 和队列，A 用量为 0。

当前配置下 B 的任务未被 Kueue 管理，仍会占用节点上的 4 卡。

对照 Job UID 与 Workload 的 owner。B 没有 default LQ，当前策略下这份无标签任务绕过队列核算。

**用 lab 对照 · 只读**

`lab trace` · 输入 Job 名和 -n 命名空间。按 Job UID 关联 Workload 和最新所属 Pod，显示暂停、预留原因、准入、型号和节点。横线表示无值，末尾附队列汇总。多 Pod 作业需查看全部副本。

```
lab trace train-plain -n tenant-b
```{{exec}}

**验证**

```
lab check 5
```{{exec}}

**排查建议**

检查 B 是否意外创建了 default 队列，或 Job 是否带队列标签。

---

查看完整清单（可选）

**Job · tenant-b train-plain**

`cat /opt/kueue-labs/resources/train-plain.yaml`{{exec}}
