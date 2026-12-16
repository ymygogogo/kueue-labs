## 剩两卡，再申请四卡

提交四卡任务并记录 UID。排队请求会增加 USED 吗？

```
kubectl apply -f /opt/kueue-labs/resources/train-a-02.yaml
lab remember train-a-02 -n tenant-a
lab check 4
lab trace train-a-02 -n tenant-a
lab gpu
```{{exec}}

**预期结果**

> 任务等待配额，已用 6，剩余 2。节点上还有 58 卡。

四卡请求需要完整预留，剩余两卡无法满足。

**排查建议**

用 kubectl describe workloads -n tenant-a 查看 QuotaReserved。

---

查看完整清单（可选）

**Job · tenant-a train-a-02**

`cat /opt/kueue-labs/resources/train-a-02.yaml`{{exec}}
