## 实验完成 · 04

审计命名空间标签和队列绑定的修改权限，配合 Kubernetes RBAC 使用 Kueue 策略。

- ✓ A 使用 8 张 A100，B 使用 8 张 H100。
- ✓ test-b 显示 Misconfigured，train-b 继续运行。
- ✓ test-b 进入运行状态，A 占 8 卡，B 占 9 卡。

## 思考题

- 为什么两个团队可以使用同名队列？
- 哪个标签决定租户归属？谁应有权修改？

**[下一章 → 05 任务与 Workload](https://killercoda.com/ymygogogo/scenario/05-workload-zh)**

下一章会打开独立集群，请在新环境中安装该章依赖。

[返回课程目录](https://killercoda.com/ymygogogo)

---

[快速入门](https://kueue.sigs.k8s.io/v0.21/docs/getting-started/quick-start/) · [KWOK](https://kwok.sigs.k8s.io/) · [API](https://kueue.sigs.k8s.io/docs/reference/kueue.v1beta2/)
