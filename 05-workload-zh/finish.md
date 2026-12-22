## 实验完成 · 05

按 Job UID 追踪归属，用 Workload 条件解释准入，用 Pod 确认落点。生产中应分别监控排队时长和启动时长。

- ✓ suspended 为 true，原因是 WaitingForQuota，pod 显示短横线。
- ✓ UID 未变，reserved 和 admitted 均为 True，USED 为 4。
- ✓ 原 Job 的 Pod 在 A100 节点上显示 Running。
- ✓ 两个任务都已完成，USED 与 RESERVED 归零，64 张模拟卡全部空闲。

## 生产环境怎么查

记录上下文、命名空间、时间和 Job UID。按实际环境替换示例名称。

- 无 Workload → `kubectl describe job train-a-02 -n tenant-a`，查事件、接管范围和队列标签。
- 未预留 → `kubectl describe workloads.kueue.x-k8s.io -n tenant-a`，匹配 owner UID，再查 reason、message、队列和型号。
- 已预留未准入 → 查外部检查与拓扑要求。
- 已准入无 Pod → 查 suspend、Job 事件、RBAC 和 ResourceQuota。
- Pending → `kubectl describe pods -n tenant-a -l batch.kubernetes.io/job-name=train-a-02`，先读 PodScheduled。已绑定再查镜像、挂载和容器错误。
- Complete → 核对 Finished 和两份 CQ Total。先排除其他活跃任务，再判断额度是否未释放。

## 思考题

- 为什么 Job 存在却没有 Pod？
- 如何证明恢复的是原来的 Job？

[返回课程目录](https://killercoda.com/kueue)

---

[快速入门](https://kueue.sigs.k8s.io/v0.21/docs/getting-started/quick-start/) · [KWOK](https://kwok.sigs.k8s.io/) · [API](https://kueue.sigs.k8s.io/docs/reference/kueue.v1beta2/)
