## 不指定型号会怎样？

再提交一个两卡任务，去掉型号限制。两种卡都有足够额度。

```
kubectl apply -f /opt/kueue-labs/resources/train-auto.yaml
lab check 6
lab trace train-auto -n tenant-a
lab jobs
```{{exec}}

**预期结果**

> 分配 gpu-a100，A100 用量升至 4，H100 保持 2。

在当前策略、两种额度都够用的条件下，按列表顺序选择第一个匹配项。

**排查建议**

检查 ClusterQueue 的 resourceGroups 中的顺序。

---

查看完整清单（可选）

**Job · tenant-a train-auto**

`cat /opt/kueue-labs/resources/train-auto.yaml`{{exec}}
