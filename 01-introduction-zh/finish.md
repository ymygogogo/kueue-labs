## 实验完成 · 01

你在不扩容、不重新提交任务的情况下，让 four 自动获得了配额。

- ✓ tenant-a-cq 为 Active=True，GPU nominalQuota 为 8。
- ✓ four 的 suspend=true，原因 WaitingForQuota，没有对应 Pod。团队用量仍为 8/8。
- ✓ four 的 UID 不变，suspend=false，Pod 变为 Running，团队用量降至 4/8。
- ✓ 两个 Job 均为 Complete，GPU 预留量为 0，集群空闲 64 卡。

## 思考题

- 为什么还有 56 张空闲卡，four 却没有 Pod？
- 谁决定 Job 能否启动，谁决定 Pod 落在哪个节点？
- 再增加一台 A100 节点会改变团队的八卡配额吗？

**[下一章 → 02 资源类型 ResourceFlavor](https://killercoda.com/ymygogogo/scenario/02-resource-flavor-zh)**

下一章会打开独立集群，请在新环境中安装该章依赖。

[返回课程目录](https://killercoda.com/ymygogogo)

---

[快速入门](https://kueue.sigs.k8s.io/v0.21/docs/getting-started/quick-start/) · [KWOK](https://kwok.sigs.k8s.io/) · [API](https://kueue.sigs.k8s.io/docs/reference/kueue.v1beta2/)
