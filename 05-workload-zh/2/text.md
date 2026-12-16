## 占满八卡额度

先让预训练持续运行，为研究员的小实验制造排队条件。

```
kubectl apply -f /opt/kueue-labs/resources/train-a-01.yaml
lab check 2
lab quota
lab jobs
```{{exec}}

**预期结果**

> USED 升至 8，FREE 降至 0。

KWOK 让模拟 Pod 保持运行，直到你触发完成。

**排查建议**

检查 lab trace train-a-01 -n tenant-a。

---

查看完整清单（可选）

**Job · tenant-a train-a-01**

`cat /opt/kueue-labs/resources/train-a-01.yaml`{{exec}}
