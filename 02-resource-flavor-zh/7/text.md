## 请求不存在的型号

训练配置里还写着 NVIDIA-V100。失败是因为没有额度吗？

**动手操作**

```
kubectl apply -f /opt/kueue-labs/resources/train-invalid.yaml
```{{exec}}

**查看准入条件与分配结果**

```
kubectl get job train-invalid -n tenant-a -o json |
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
kubectl get pods -n tenant-a -l batch.kubernetes.io/job-name=train-invalid -o wide
```{{exec}}

**预期结果**

> 原因 NoMatchingFlavor，没有 Pod，总用量仍为 6。

两种 Flavor 都不满足选择器。增加 A100 额度也无法匹配 V100。

NoMatchingFlavor 发生在预留前。还没有 Pod，查节点调度事件解释不了这次失败。

**用 lab 对照 · 只读**

`trace ← Job UID` 

```
lab trace train-invalid -n tenant-a
```{{exec}}

**验证**

```
lab check 7
```{{exec}}

**排查建议**

检查该 Workload 中 QuotaReserved 的 message。

---

查看完整清单（可选）

**Job · tenant-a train-invalid**

`cat /opt/kueue-labs/resources/train-invalid.yaml`{{exec}}
