<p align="center"><a href="https://killercoda.com/kueue/scenario/01-introduction">English</a> | <strong>中文</strong></p>

Job 是谁暂停的？用 20 分钟对照两次未指定队列的提交，追踪 Webhook、控制器和调度器。

建议手动安装，查看固定版本的清单。开始时没有租户队列。

**实验环境** · 两个真实节点运行 Kubernetes、KWOK 和 Kueue。8 个虚拟节点共声明 64 张模拟 GPU，虚拟节点上的 Pod 不执行容器。

```text
Job → Webhook → Workload
LocalQueue → ClusterQueue → Flavor
Admitted → Job controller → Pod
kube-scheduler → Node
```
