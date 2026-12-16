<p align="center"><a href="https://killercoda.com/kueue/scenario/00-virtual-gpu-cluster">English</a> | <strong>中文</strong></p>

同样申请 4 张 A100，为什么 B 队能跑，A 队却要等？用 10～15 分钟验证两支团队的配额隔离。

安装控制器，准备两个独立的八卡 A100 队列。三个训练任务都由你提交。

**实验环境** · 两个真实节点运行 Kubernetes、KWOK 和 Kueue。8 个虚拟节点共声明 64 张模拟 GPU，虚拟节点上的 Pod 不执行容器。

```text
Team A → 8 A100  |  Team B → 8 A100
Cohort = none
```
