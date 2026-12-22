## 修正型号并重提

撤回暂停任务，改为 A100 后重建。核对新的 UID 和实际落点。

**操作前核对**

```
kubectl get job train-invalid -n tenant-a -o custom-columns=UID:.metadata.uid
```{{exec}}

**动手操作**

```
kubectl delete job train-invalid -n tenant-a --ignore-not-found --cascade=foreground --timeout=90s
kubectl apply -f /opt/kueue-labs/resources/train-corrected.yaml
```{{exec}}

**查看准入条件与分配结果**

```
kubectl get job train-corrected -n tenant-a -o json |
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
kubectl get pods -n tenant-a -l batch.kubernetes.io/job-name=train-corrected -o wide
```{{exec}}

**预期结果**

> 新任务在 A100 运行，总用量升至 8。

重建 Job 可以替换不可直接修改的 Pod 模板。原 Workload 随所属 Job 删除。

旧 UID 和新 UID 应不同。这次替换了任务，和暂停后原任务恢复有区别。 若名称相同也必须核对 UID。

**用 lab 对照 · 只读**

`trace ← Job UID` `jobs ← Job UID` 

```
lab trace train-corrected -n tenant-a
lab jobs
```{{exec}}

**验证**

```
lab check 8
```{{exec}}

**排查建议**

再次提交前确认旧 Job 已删除。

---

查看完整清单（可选）

**Job · tenant-a train-corrected**

`cat /opt/kueue-labs/resources/train-corrected.yaml`{{exec}}
