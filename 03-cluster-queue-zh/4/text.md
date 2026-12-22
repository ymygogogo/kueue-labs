## 剩两卡，再申请四卡

提交四卡任务并记录 UID。排队请求会增加 USED 吗？

**动手操作**

`lab remember` · 按名称和命名空间将 Job UID 写入实验目录。同名重建后 UID 改变，后续检查会失败。

```
kubectl apply -f /opt/kueue-labs/resources/train-a-02.yaml
lab remember train-a-02 -n tenant-a
```{{exec}}

**查看准入条件与分配结果**

```
kubectl get job train-a-02 -n tenant-a -o json |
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
kubectl get pods -n tenant-a -l batch.kubernetes.io/job-name=train-a-02 -o wide
kubectl get nodes \
  -o custom-columns='NODE:.metadata.name,GPU:.status.allocatable.nvidia\.com/gpu,MODEL:.metadata.labels.nvidia\.com/gpu\.product'
kubectl get pods -A -o json | jq -r '
  .items[] | select(.spec.nodeName and
    .status.phase!="Succeeded" and .status.phase!="Failed") |
  . as $p | .spec.containers[] |
  .resources.requests["nvidia.com/gpu"] // empty |
  [$p.metadata.name,$p.spec.nodeName,.] | @tsv'
```{{exec}}

**预期结果**

> 任务等待配额，已用 6，剩余 2。节点上还有 58 卡。

四卡请求需要完整预留，剩余两卡无法满足。

这份排队请求不会先拿走剩余两卡。读完原因后，逐项比较所有资源。

**用 lab 对照 · 只读**

`lab trace` · 输入 Job 名和 -n 命名空间。按 Job UID 关联 Workload 和最新所属 Pod，显示暂停、预留原因、准入、型号和节点。横线表示无值，末尾附队列汇总。多 Pod 作业需查看全部副本。

`lab gpu` · 按虚拟节点统计。TOTAL 取 allocatable，REQUESTED 汇总已绑定且未结束的 Pod 普通容器 GPU 请求。FREE 是两者之差，无法衡量 GPU 实际利用率。

```
lab trace train-a-02 -n tenant-a
lab gpu
```{{exec}}

**验证**

```
lab check 4
```{{exec}}

**排查建议**

用 kubectl describe workloads -n tenant-a 查看 QuotaReserved。

---

查看完整清单（可选）

**Job · tenant-a train-a-02**

`cat /opt/kueue-labs/resources/train-a-02.yaml`{{exec}}
