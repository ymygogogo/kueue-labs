<p align="center"><a href="https://killercoda.com/kueue/scenario/05-workload">English</a> | <strong>中文</strong></p>

用 20 分钟跟踪一个四卡实验从提交到结束的全过程，证明排队前后是同一个任务。

准备一个八卡 A100 队列。你将创建两个竞争任务并模拟它们退出。

**实验环境** · 两个真实节点运行 Kubernetes、KWOK 和 Kueue。8 个虚拟节点共声明 64 张模拟 GPU，虚拟节点上的 Pod 不执行容器。

```text
Job → Workload → QuotaReserved → Admitted
Job resumed → Pod → Finished
```
