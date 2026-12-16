## 有余量却无法提交新任务？

B 还剩 4 卡。提交一个单卡任务，记录 UID。哪个条件失败了？

```
kubectl apply -f /opt/kueue-labs/resources/train-b-02.yaml
lab remember train-b-02 -n tenant-b
lab check 6
lab trace train-b-02 -n tenant-b
kubectl describe workloads -n tenant-b | tail -22
```{{exec}}

**预期结果**

> 原因为 Misconfigured，没有对应 Pod，B 仍用 4/8。

额度足够，命名空间却不满足队列的准入范围。

**排查建议**

查看 QuotaReserved 的 message。

---

查看完整清单（可选）

**Job · tenant-b train-b-02**

`cat /opt/kueue-labs/resources/train-b-02.yaml`{{exec}}
