## 实验完成 · 04

提交入口由 Namespace 和队列名共同定位。后端预算和租户匹配条件需要同时满足。

- ✓ 两个 default 都 Active，各自指向不同的 ClusterQueue。
- ✓ A 使用 4 张 A100，B 使用 4 张 H100。
- ✓ B 的原任务恢复，H100 使用量为 5。A 仍使用 4 张 A100。

生产中通过 RBAC 控制谁能提交 Job、修改入口和编辑 Namespace 标签。限制高权限变更并审计，不要依靠队列名实现访问控制。

## 思考题

- 两个同名入口何时共享额度？
- 为什么只改标签就能恢复？

**[下一章 → 05 追踪 Job 与 Workload](https://killercoda.com/kueue/scenario/05-workload-zh)**

下一章会打开独立集群，请在新环境中安装该章依赖。

[返回课程目录](https://killercoda.com/kueue)

---

[快速入门](https://kueue.sigs.k8s.io/v0.21/docs/getting-started/quick-start/) · [KWOK](https://kwok.sigs.k8s.io/) · [API](https://kueue.sigs.k8s.io/docs/reference/kueue.v1beta2/)
