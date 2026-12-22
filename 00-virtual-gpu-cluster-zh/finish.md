## 实验完成 · 00

节点有空闲卡，团队却可能没有可用配额。先查队列和 Workload，再查节点。下一章追踪是谁暂停了 Job。

- ✓ suspended=true，原因 WaitingForQuota，pod 显示横线。A 仍用 8/8。
- ✓ A 的第二个任务仍为 Queued，B 的任务 Running，使用 4/8。
- ✓ UID 没变，suspended=false，两个团队各用 4/8。
- ✓ 三个任务全部完成，两队均为 0/8，集群空闲 64 卡。

## 生产环境怎么查

执行 `kubectl get localqueues.kueue.x-k8s.io -A -o wide`，沿引用执行 `kubectl describe clusterqueue tenant-a-cq`。将 GPU Total 与实际节点的 Pod 请求对照，留意未接管的任务。

## 思考题

- 什么证据能排除 Pod 选不到节点？
- 为什么 B 后提交却先启动？加节点会提高 A 的配额吗？

**[下一章 → 01 安装与架构](https://killercoda.com/kueue/scenario/01-introduction-zh)**

下一章会打开独立集群，请在新环境中安装该章依赖。

[返回课程目录](https://killercoda.com/kueue)

---

[快速入门](https://kueue.sigs.k8s.io/v0.21/docs/getting-started/quick-start/) · [KWOK](https://kwok.sigs.k8s.io/) · [API](https://kueue.sigs.k8s.io/docs/reference/kueue.v1beta2/)
