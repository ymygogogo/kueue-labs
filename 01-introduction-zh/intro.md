<p align="center"><a href="https://killercoda.com/ymygogogo/scenario/01-introduction">English</a> | <strong>中文</strong></p>

集群还有 56 张空闲卡，为什么一个四卡任务连 Pod 都没有？用 25～30 分钟搭建团队队列，让两个训练任务先后运行。

安装 KWOK 和 Kueue。你将亲手创建资源类型、两级队列和两个 Job。

**实验环境** · 两个真实节点运行 Kubernetes、KWOK 和 Kueue。8 个虚拟节点共声明 64 张模拟 GPU，虚拟节点上的 Pod 不执行容器。

```text
Job → Workload → LocalQueue
default → tenant-a-cq → gpu-a100
Admitted=True → Pod → kube-scheduler
KWOK → Succeeded → quota released
```
