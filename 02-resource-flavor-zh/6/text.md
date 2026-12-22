## 不指定型号会怎样？

再提交一个两卡任务，去掉型号限制。两种卡都有足够额度。

**动手操作**

```
kubectl apply -f /opt/kueue-labs/resources/train-auto.yaml
```{{exec}}

**查看准入条件与分配结果**

```
kubectl get job train-auto -n tenant-a -o json |
  jq '{uid:.metadata.uid,labels:.metadata.labels,suspend:.spec.suspend}'
kubectl get workloads.kueue.x-k8s.io -n tenant-a -o json |
  jq '.items[] | {job:[.metadata.ownerReferences[]? | select(.controller) | .name],
    queue:.spec.queueName,
    conditions:[.status.conditions[]? |
      select(.type=="QuotaReserved" or .type=="Admitted") |
      {type,status,reason,message}],
    flavor:[.status.admission.podSetAssignments[]?.flavors]}'
```{{exec}}

**用 kubectl 观察**

```
kubectl get pods -n tenant-a -l batch.kubernetes.io/job-name=train-auto -o wide
```{{exec}}

**预期结果**

> 分配 gpu-a100，A100 用量升至 4，H100 保持 2。

在当前策略、两种额度都够用的条件下，按列表顺序选择第一个匹配项。

对比提交清单和返回的 Job，恢复后的 selector 可能含有已分配 Flavor 注入的标签。

**用 lab 对照 · 只读**

`lab trace` · 输入 Job 名和 -n 命名空间。按 Job UID 关联 Workload 和最新所属 Pod，显示暂停、预留原因、准入、型号和节点。横线表示无值，末尾附队列汇总。多 Pod 作业需查看全部副本。

`jobs ← Job UID` 

```
lab trace train-auto -n tenant-a
lab jobs
```{{exec}}

**验证**

```
lab check 6
```{{exec}}

**排查建议**

检查 ClusterQueue 的 resourceGroups 中的顺序。

---

查看完整清单（可选）

**Job · tenant-a train-auto**

`cat /opt/kueue-labs/resources/train-auto.yaml`{{exec}}
