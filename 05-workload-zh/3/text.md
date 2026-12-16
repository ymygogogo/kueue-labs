## 提交四卡实验

现在会立即出现 Pod 吗？把 Job UID 记录到本地，稍后对比。

```
kubectl apply -f /opt/kueue-labs/resources/train-a-02.yaml
lab remember train-a-02 -n tenant-a
lab check 3
lab trace train-a-02 -n tenant-a
```{{exec}}

**预期结果**

> suspended 为 true，原因是 WaitingForQuota，pod 显示短横线。

Job 暂停时不会创建新 Pod，调度器还没有收到请求。

**排查建议**

确认 train-a-01 仍占用八卡。

---

查看完整清单（可选）

**Job · tenant-a train-a-02**

`cat /opt/kueue-labs/resources/train-a-02.yaml`{{exec}}
