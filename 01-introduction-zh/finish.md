## 实验完成 · 01

Webhook 处理写请求，控制器持续协调。交付前把 API、服务端点和真实任务分开验收。

- ✓ 两种控制器都在真实 Worker，核心 API 可发现。
- ✓ 试提交返回 suspend=true，未保存测试 Job。只有 A 有 default。
- ✓ B 的普通任务运行且无对应 Workload。A 的默认任务进入队列等待。
- ✓ A 的原默认任务使用 4 卡，B 的普通任务仍在运行。

排查顺序：API 发现 → Webhook 服务端点与证书 → 控制器日志、配置与权限 → Workload 状态。

## 思考题

- 为什么试提交没有产生 Workload？
- 两个未标记 Job 为什么结果不同？

**[下一章 → 02 资源类型 ResourceFlavor](https://killercoda.com/kueue/scenario/02-resource-flavor-zh)**

下一章会打开独立集群，请在新环境中安装该章依赖。

[返回课程目录](https://killercoda.com/kueue)

---

[快速入门](https://kueue.sigs.k8s.io/v0.21/docs/getting-started/quick-start/) · [KWOK](https://kwok.sigs.k8s.io/) · [API](https://kueue.sigs.k8s.io/docs/reference/kueue.v1beta2/)
