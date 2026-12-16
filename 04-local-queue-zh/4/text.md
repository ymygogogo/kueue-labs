## 提交等量请求

每队申请 4 卡，不指定型号。对照每个 Workload 的 Flavor 和 Pod 所在节点。

```
kubectl apply -f /opt/kueue-labs/resources/train-a-02.yaml
kubectl apply -f /opt/kueue-labs/resources/train-b-01.yaml
lab check 4
lab workloads
lab jobs
lab quota
```{{exec}}

**预期结果**

> A 落到 A100，B 落到 H100，两队各用 4/8。

同名入口对应不同的集群队列，提供不同型号的资源。

**排查建议**

核对两个 ClusterQueue 的 Flavor 列表。

---

查看完整清单（可选）

**Job · tenant-a train-a-02**

`cat /opt/kueue-labs/resources/train-a-02.yaml`{{exec}}

**Job · tenant-b train-b-01**

`cat /opt/kueue-labs/resources/train-b-01.yaml`{{exec}}
