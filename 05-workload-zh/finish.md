## 实验完成 · 05

按 Job UID 追踪归属，用 Workload 条件解释准入，用 Pod 确认落点。生产中应分别监控排队时长和启动时长。

- ✓ suspended 为 true，原因是 WaitingForQuota，pod 显示短横线。
- ✓ UID 未变，reserved 和 admitted 均为 True，USED 为 4。
- ✓ 原 Job 的 Pod 在 A100 节点上显示 Running。
- ✓ 两个任务都已完成，USED 与 RESERVED 归零，64 张模拟卡全部空闲。

## 思考题

- 为什么 Job 存在却没有 Pod？
- 如何证明恢复的是原来的 Job？

[返回课程目录](https://killercoda.com/kueue)

---

[快速入门](https://kueue.sigs.k8s.io/v0.21/docs/getting-started/quick-start/) · [KWOK](https://kwok.sigs.k8s.io/) · [API](https://kueue.sigs.k8s.io/docs/reference/kueue.v1beta2/)
