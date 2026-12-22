## 实验完成 · 03

提高配额就能改变准入结果，全程没有增加节点。下一章控制哪些团队能够使用队列。

- ✓ 预留 6，已用 6，剩余 2。
- ✓ 任务等待配额，已用 6，剩余 2。节点上还有 58 卡。
- ✓ 两个任务都在运行，已用 10，剩余 6，原任务 UID 不变。
- ✓ 配额 8，已用 4，剩余 4。

## 生产环境怎么查

执行 `kubectl describe clusterqueue tenant-a-cq`。同一 Flavor 和资源分别计算两列超额量 `max(0, Total − nominalQuota)`。Total 已含 borrowed。borrowingLimit 是借用上限，无法据此确认具体出借者。

**推演答案** · 批准前 BR=4、BU=0。批准后两列都是 12，各含借入 4 卡。FREE 为 −4，表示超出名义额度四卡。不能把两个 4 相加。

## 思考题

- 两个任务同时准入最少需要几卡配额？
- 只增加 CPU 配额有用吗？

**[下一章 → 04 租户入口 LocalQueue](https://killercoda.com/kueue/scenario/04-local-queue-zh)**

下一章会打开独立集群，请在新环境中安装该章依赖。

[返回课程目录](https://killercoda.com/kueue)

---

[快速入门](https://kueue.sigs.k8s.io/v0.21/docs/getting-started/quick-start/) · [KWOK](https://kwok.sigs.k8s.io/) · [API](https://kueue.sigs.k8s.io/docs/reference/kueue.v1beta2/)
