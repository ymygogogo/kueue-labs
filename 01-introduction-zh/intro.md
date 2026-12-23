<p align="center"><a href="https://killercoda.com/kueue/scenario/01-introduction">English</a> | <strong>中文</strong></p>

平台要接管训练任务。用约 25 分钟检查安装、试提交并证明默认入口会改变任务行为。

建议手动安装，查看固定版本的清单。开始时没有租户队列。

**实验环境** · 两个真实节点运行 Kubernetes、KWOK 和 Kueue。8 个虚拟节点共声明 64 张模拟 GPU，虚拟节点上的 Pod 不执行容器。

```text
API → Webhook → Job
  → Workload → Admission
  → Job controller → Pod → Scheduler
```
