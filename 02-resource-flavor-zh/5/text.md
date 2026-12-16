## 指定型号运行

两个任务各申请两卡，只改变型号选择器。对照分配的 Flavor 与实际节点。

```
kubectl apply -f /opt/kueue-labs/resources/train-a100.yaml
kubectl apply -f /opt/kueue-labs/resources/train-h100.yaml
lab check 5
lab workloads
lab jobs
lab quota
```{{exec}}

**预期结果**

> 两个任务分别落到 A100 和 H100，各占 2 卡。

Pod 的型号选择器在预留前排除了另一种卡。

**排查建议**

用 lab trace train-h100 -n tenant-a 对照选择器与分配结果。

---

查看完整清单（可选）

**Job · tenant-a train-a100**

`cat /opt/kueue-labs/resources/train-a100.yaml`{{exec}}

**Job · tenant-a train-h100**

`cat /opt/kueue-labs/resources/train-h100.yaml`{{exec}}
