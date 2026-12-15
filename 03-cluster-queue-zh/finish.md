## 实验完成 · 03

队列用量反映准入需求。规划共享平台时，同时跟踪准入用量和已调度请求。

- ✓ four 等待配额，剩余 2 卡。
- ✓ 两个任务都在运行，已用 10/16 卡。
- ✓ six 已完成，four 仍在运行，已用 4/16 卡。

## 思考题

- 除了扩容配额，还有什么办法让 four 启动？
- 扩大队列配额会增加节点吗？

**[下一章 → 04 本地队列 LocalQueue](https://killercoda.com/ymygogogo/scenario/04-local-queue-zh)**

下一章会打开独立集群，请在新环境中安装该章依赖。

[返回课程目录](https://killercoda.com/ymygogogo)

---

[快速入门](https://kueue.sigs.k8s.io/v0.21/docs/getting-started/quick-start/) · [KWOK](https://kwok.sigs.k8s.io/) · [API](https://kueue.sigs.k8s.io/docs/reference/kueue.v1beta2/)
