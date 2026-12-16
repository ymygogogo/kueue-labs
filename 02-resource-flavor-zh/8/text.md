## 修正型号并重提

撤回暂停任务，改为 A100 后重建。核对新的 UID 和实际落点。

```
kubectl delete job train-invalid -n tenant-a --ignore-not-found --cascade=foreground --timeout=90s
kubectl apply -f /opt/kueue-labs/resources/train-corrected.yaml
lab check 8
lab trace train-corrected -n tenant-a
lab jobs
```{{exec}}

**预期结果**

> 新任务在 A100 运行，总用量升至 8。

重建 Job 可以替换不可直接修改的 Pod 模板。原 Workload 随所属 Job 删除。

**排查建议**

再次提交前确认旧 Job 已删除。

---

查看完整清单（可选）

**Job · tenant-a train-corrected**

`cat /opt/kueue-labs/resources/train-corrected.yaml`{{exec}}
