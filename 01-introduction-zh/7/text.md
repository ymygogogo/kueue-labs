## 同样不写标签，换到 A 队

对照 train-default 与 train-plain。两个 Job 都未写队列标签，同样请求 4 卡。查看 A 中实际保存的标签。

两份源清单都没写 queue-name。比较保存后的标签。本实验变更了命名空间和可用入口，全局策略保持不变。

**动手操作**

`lab remember` · 按名称和命名空间将 Job UID 写入实验目录。同名重建后 UID 改变，后续检查会失败。

```
kubectl apply -f /opt/kueue-labs/resources/train-default.yaml
lab remember train-default -n tenant-a
```{{exec}}

**查看准入条件与分配结果**

```
kubectl get job train-default -n tenant-a -o json |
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
kubectl get pods -n tenant-a -l batch.kubernetes.io/job-name=train-default -o wide
```{{exec}}

**预期结果**

> API 自动补上 queue-name=default。任务因 WaitingForQuota 暂停，没有 Pod。

此配置下名为 default 的 LocalQueue 触发自动分配。迁移到其他集群时要核实版本和控制策略。

输出节选

```text
kueue.x-k8s.io/queue-name=default
suspend: true
```

**用 lab 对照 · 只读**

`trace ← Job UID` 

```
lab trace train-default -n tenant-a
```{{exec}}

**验证**

```
lab check 7
```{{exec}}

**排查建议**

对照提交清单和 kubectl get job train-default -n tenant-a -o yaml。

---

查看完整清单（可选）

**Job · tenant-a train-default**

`cat /opt/kueue-labs/resources/train-default.yaml`{{exec}}
