## 还剩 56 卡，为什么没有第二个 Pod？

A 队再申请 4 卡。记下 train-a-02 的 UID，查看 suspended、reason 和 pod，再到 Pod 列表找它。

```
kubectl apply -f /opt/kueue-labs/resources/train-a-02.yaml
lab remember train-a-02 -n tenant-a
lab check 3
lab trace train-a-02 -n tenant-a
kubectl get pods -n tenant-a
```{{exec}}

**预期结果**

> suspended=true，原因 WaitingForQuota，pod 显示横线。A 仍用 8/8。

4 卡请求超过剩余的 0 卡。Kueue 让 Job 继续暂停，调度器还没收到 Pod。

**排查建议**

运行 kubectl describe workloads -n tenant-a 检查 QuotaReserved。

---

查看完整清单（可选）

**Job · tenant-a train-a-02**

`cat /opt/kueue-labs/resources/train-a-02.yaml`{{exec}}
