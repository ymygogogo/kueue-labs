## 实验完成 · 02

设计训练任务时同时核对单机容量与池配额。生产中可将分布式训练拆分到多个兼容的 Worker。

- ✓ on-a 在 A100，on-h 在 H100，共绑定 4 卡。
- ✓ nine 已准入，Pod 仍为 Pending。准入用量 13 卡，实际绑定 4 卡。
- ✓ train 在 A100 上运行。准入用量与已绑定量都为 12 卡。

## 思考题

- 为什么还没找到合适节点，nine 就能获得准入？
- 配额翻倍能让九卡单 Pod 放得下吗？

**[下一章 → 03 集群队列 ClusterQueue](https://killercoda.com/ymygogogo/scenario/03-cluster-queue-zh)**

下一章会打开独立集群，请在新环境中安装该章依赖。

[返回课程目录](https://killercoda.com/ymygogogo)

---

[快速入门](https://kueue.sigs.k8s.io/v0.21/docs/getting-started/quick-start/) · [KWOK](https://kwok.sigs.k8s.io/) · [API](https://kueue.sigs.k8s.io/docs/reference/kueue.v1beta2/)
