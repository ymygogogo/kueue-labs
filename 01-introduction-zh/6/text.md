## 用明确指定的队列占满配额

A 队明确指定 queue-name=default，申请 8 卡。找出 Workload、准入结果和绑定节点。

```
kubectl apply -f /opt/kueue-labs/resources/train-a-01.yaml
lab check 6
lab trace train-a-01 -n tenant-a
lab gpu
```{{exec}}

**预期结果**

> A 使用 8/8，节点累计已绑定 12 卡。

多出的 4 卡来自 B 的普通任务。排查容量要同时看节点请求和队列用量。

**排查建议**

用 lab summary 排查额外任务。

---

查看完整清单（可选）

**Job · tenant-a train-a-01**

`cat /opt/kueue-labs/resources/train-a-01.yaml`{{exec}}
