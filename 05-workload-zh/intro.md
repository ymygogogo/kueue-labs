<p align="center"><a href="https://killercoda.com/kueue/scenario/05-workload">English</a> | <strong>中文</strong></p>

值班工单只给出 tenant-a 和 train-a-02。用约 25 分钟从提交记录追到节点，交付一份能复查的诊断。

准备一个八卡 A100 队列。你将创建两个竞争任务并模拟它们退出。

**实验环境** · 两个真实节点运行 Kubernetes、KWOK 和 Kueue。8 个虚拟节点共声明 64 张模拟 GPU，虚拟节点上的 Pod 不执行容器。

```text
Job UID → Workload → admission
Job UID → Pod → nodeName
```
