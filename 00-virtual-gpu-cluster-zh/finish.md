## 实验完成 · 00

先确定额度属于哪个队列，再判断集群能否放下 Pod。

- ✓ A 已用 8，B 已用 0，集群还可分配 56 卡。
- ✓ A 的新任务等待，B 启动。两池分别用 8、4 卡。
- ✓ 三个 Job 完成，两队使用量归零，64 卡全部归还。

真实 GPU 利用率需要设备遥测。这里的已用量表示已准入的资源请求，KWOK 不执行训练。

## 思考题

- 为什么 B 不用等 A？
- 如何证明微调没有重建？

**[下一章 → 01 安装与架构](https://killercoda.com/kueue/scenario/01-introduction-zh)**

下一章会打开独立集群，请在新环境中安装该章依赖。

[返回课程目录](https://killercoda.com/kueue)

---

[快速入门](https://kueue.sigs.k8s.io/v0.21/docs/getting-started/quick-start/) · [KWOK](https://kwok.sigs.k8s.io/) · [API](https://kueue.sigs.k8s.io/docs/reference/kueue.v1beta2/)
