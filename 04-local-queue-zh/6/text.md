## 有余量却无法提交新任务？

B 还剩 4 卡。提交一个单卡任务，记录 UID。哪个条件失败了？

**动手操作**

`lab remember` · 按名称和命名空间将 Job UID 写入实验目录。同名重建后 UID 改变，后续检查会失败。

```
kubectl apply -f /opt/kueue-labs/resources/train-b-02.yaml
lab remember train-b-02 -n tenant-b
```{{exec}}

**查看准入条件与分配结果**

```
kubectl get job train-b-02 -n tenant-b -o json |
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
kubectl get pods -n tenant-b -l batch.kubernetes.io/job-name=train-b-02 -o wide
```{{exec}}

**预期结果**

> 原因为 Misconfigured，没有对应 Pod，B 仍用 4/8。

额度足够，命名空间却不满足队列的准入范围。

读取 QuotaReserved 的 message。没有新 Pod 且还有四卡余额，扩额前先核对成员资格。

**用 lab 对照 · 只读**

`lab trace` · 输入 Job 名和 -n 命名空间。按 Job UID 关联 Workload 和最新所属 Pod，显示暂停、预留原因、准入、型号和节点。横线表示无值，末尾附队列汇总。多 Pod 作业需查看全部副本。

```
lab trace train-b-02 -n tenant-b
```{{exec}}

**验证**

```
lab check 6
```{{exec}}

**排查建议**

查看 QuotaReserved 的 message。

---

查看完整清单（可选）

**Job · tenant-b train-b-02**

`cat /opt/kueue-labs/resources/train-b-02.yaml`{{exec}}
