## 实验完成 · 02

从 Workload 看获批型号，从 Pod 的 NODE 查实际落点。

- ✓ 两个 Flavor 共用一个入口，各有 16 卡额度。
- ✓ A100 计 4 卡，H100 计 2 卡。
- ✓ 旧任务删除，新任务准入。A100 已用 6，H100 已用 2。
- ✓ A100 已准入 15，H100 已准入 2。已绑定请求共 8 卡，另 9 卡未绑定。

单 Pod 不能跨节点拼卡。真实分布式训练需要框架支持，并重新设计每个副本的请求和通信。

## 思考题

- 为什么增加队列配额无法解决单 Pod 九卡问题？
- 哪一层可以看到分配的 Flavor？

**[下一章 → 03 集群队列 ClusterQueue](https://killercoda.com/kueue/scenario/03-cluster-queue-zh)**

下一章会打开独立集群，请在新环境中安装该章依赖。

[返回课程目录](https://killercoda.com/kueue)

---

[快速入门](https://kueue.sigs.k8s.io/v0.21/docs/getting-started/quick-start/) · [KWOK](https://kwok.sigs.k8s.io/) · [API](https://kueue.sigs.k8s.io/docs/reference/kueue.v1beta2/)
