## A 队先用完 8 卡

A 队启动预训练，一次申请 8 张卡。先算一算团队和集群各剩多少。

```
kubectl apply -f /opt/kueue-labs/resources/train-a-01.yaml
lab check 2
lab jobs
lab quota
lab gpu
```{{exec}}

**预期结果**

> train-a-01 为 Running，A 用 8/8，B 用 0/8，集群还剩 56 卡。

Pod 绑定到一台 A100 节点，另外三台仍有 24 张 A100。

**排查建议**

用 lab trace train-a-01 -n tenant-a 查看实际绑定节点。

---

查看完整清单（可选）

**Job · tenant-a train-a-01**

`cat /opt/kueue-labs/resources/train-a-01.yaml`{{exec}}
