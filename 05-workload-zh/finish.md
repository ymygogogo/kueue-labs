## 实验完成 · 05

交班记录应写明 UID、最近的条件、已核对的配额、节点和复验结果。

- ✓ 两份 Job 各有一个 Workload，只有预训练有活动 Pod。
- ✓ 原任务没有 Pod，等待原因是八卡额度已占满。
- ✓ 原四卡任务准入，Pod 绑定到 A100。
- ✓ 两个 Job 已完成，两份 GPU 统计均为 0。

KWOK 不执行训练，以下最后一步需要真实节点。

**值班速查**

- 没有 Workload → 查 queue-name、默认入口、集成配置。
- QuotaReserved=False → 查 reason、Flavor、配额和租户选择器。
- 已预留未准入 → 查 status.admissionChecks。
- 已准入无 Pod → 查 Job 的 suspend、事件、控制器。
- Pod 未绑定 → 查 PodScheduled 和 FailedScheduling。
- 已绑定未运行 → 查容器状态、日志和设备。

## 思考题

- 同名重建后如何识别旧任务？
- 准入后仍 Pending 查什么？

[返回课程目录](https://killercoda.com/kueue)

---

[快速入门](https://kueue.sigs.k8s.io/v0.21/docs/getting-started/quick-start/) · [KWOK](https://kwok.sigs.k8s.io/) · [API](https://kueue.sigs.k8s.io/docs/reference/kueue.v1beta2/)
