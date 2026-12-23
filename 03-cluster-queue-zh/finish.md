## 实验完成 · 03

改动一项配额就能让原任务恢复。交付时同时保留请求、预留量和 Job UID。

- ✓ 入口 Active，A100 额度 8，预留和使用均为 0。
- ✓ 预训练占 6 卡，微调等待，池内剩 2 卡。
- ✓ 八卡预算恢复，原微调任务使用 4 卡，剩余 4 卡。

生产巡检先按 Flavor 核对预留。若启用 Cohort，还要检查共享与借用限制。borrowed 已包含在 total 中。

## 思考题

- 两个任务最少需要多少卡配额？
- 只增加 CPU 为什么无效？

**[下一章 → 04 租户入口 LocalQueue](https://killercoda.com/kueue/scenario/04-local-queue-zh)**

下一章会打开独立集群，请在新环境中安装该章依赖。

[返回课程目录](https://killercoda.com/kueue)

---

[快速入门](https://kueue.sigs.k8s.io/v0.21/docs/getting-started/quick-start/) · [KWOK](https://kwok.sigs.k8s.io/) · [API](https://kueue.sigs.k8s.io/docs/reference/kueue.v1beta2/)
