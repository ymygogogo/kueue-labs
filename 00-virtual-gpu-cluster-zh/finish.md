## 实验完成 · 00

排查空闲卡无法使用的问题时，对照 PodScheduled 和 Workload Admitted。CUDA、吞吐和驱动测试仍需真实硬件。

- ✓ 8 台节点各 8 卡，共 64 卡。每种型号各占 32 卡。
- ✓ extra 为 Pending，原因 Unschedulable，其他节点合计仍空闲 56 卡。
- ✓ extra 变为 Running，gpu-a100-01 空闲 7 卡。
- ✓ train 为 Complete，队列用量归零，FREE 恢复到 64。

## 思考题

- 为什么还剩 56 张卡，extra 却要等待？
- 没有容器进程，谁上报了 Running？

**[下一章 → 01 Kueue 入门](https://killercoda.com/ymygogogo/scenario/01-introduction-zh)**

下一章会打开独立集群，请在新环境中安装该章依赖。

[返回课程目录](https://killercoda.com/ymygogogo)

---

[快速入门](https://kueue.sigs.k8s.io/v0.21/docs/getting-started/quick-start/) · [KWOK](https://kwok.sigs.k8s.io/) · [API](https://kueue.sigs.k8s.io/docs/reference/kueue.v1beta2/)
