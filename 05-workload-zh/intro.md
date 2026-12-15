<p align="center"><a href="https://killercoda.com/ymygogogo/scenario/05-workload">English</a> | <strong>中文</strong></p>

同名训练任务重建后，哪条 Workload 记录属于本次运行？用 20 分钟跟踪 UID、准入、节点绑定和配额释放。

准备 tenant-a、gpu-a100、8 卡池和 default 队列。

**实验环境** · 两个真实节点运行 Kubernetes、KWOK 和 Kueue。8 个虚拟节点共声明 64 张模拟 GPU，虚拟节点上的 Pod 不执行容器。

```text
Job UID → Workload ownerReferences
Admitted → Running → Finished
```
