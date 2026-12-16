## 请求不存在的型号

训练配置里还写着 NVIDIA-V100。失败是因为没有额度吗？

```
kubectl apply -f /opt/kueue-labs/resources/train-invalid.yaml
lab check 7
lab trace train-invalid -n tenant-a
kubectl get workloads -n tenant-a
```{{exec}}

**预期结果**

> 原因 NoMatchingFlavor，没有 Pod，总用量仍为 6。

两种 Flavor 都不满足选择器。增加 A100 额度也无法匹配 V100。

**排查建议**

检查该 Workload 中 QuotaReserved 的 message。

---

查看完整清单（可选）

**Job · tenant-a train-invalid**

`cat /opt/kueue-labs/resources/train-invalid.yaml`{{exec}}
