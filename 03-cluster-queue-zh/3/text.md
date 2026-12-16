## 先申请六卡

提交六卡任务，在准入后读取 RESERVED、USED 和 FREE。

```
kubectl apply -f /opt/kueue-labs/resources/train-six.yaml
lab check 3
lab quota
lab jobs
```{{exec}}

**预期结果**

> 预留 6，已用 6，剩余 2。

预留记录已承诺额度，使用量记录已准入需求。当前任务运行后两者一致。

**排查建议**

执行 lab trace train-six -n tenant-a。

---

查看完整清单（可选）

**Job · tenant-a train-six**

`cat /opt/kueue-labs/resources/train-six.yaml`{{exec}}
