## 实验完成 · 04

队列名在命名空间内生效。生产中要用 RBAC 限制成员标签的修改权限。下一章按 UID 追踪单个任务。

- ✓ 两个 default 都处于激活状态，分别指向各自的集群队列。
- ✓ A 落到 A100，B 落到 H100，两队各用 4/8。
- ✓ 原因为 Misconfigured，没有对应 Pod，B 仍用 4/8。
- ✓ 原任务在 H100 启动。B 占 5/8，A 仍占 4/8。

## 生产环境怎么查

先用 `kubectl describe localqueue default -n tenant-b` 找到 CQ，检查 Active，再把 namespaceSelector 与 `kubectl get ns tenant-b --show-labels` 比较。生产中限制修改这些标签的权限。

## 思考题

- 如何区分两个 default？
- 看哪个条件可以区分标签错误与配额不足？

**[下一章 → 05 追踪 Job 与 Workload](https://killercoda.com/kueue/scenario/05-workload-zh)**

下一章会打开独立集群，请在新环境中安装该章依赖。

[返回课程目录](https://killercoda.com/kueue)

---

[快速入门](https://kueue.sigs.k8s.io/v0.21/docs/getting-started/quick-start/) · [KWOK](https://kwok.sigs.k8s.io/) · [API](https://kueue.sigs.k8s.io/docs/reference/kueue.v1beta2/)
