<p align="center"><a href="https://killercoda.com/kueue/scenario/02-resource-flavor">English</a> | <strong>中文</strong></p>

训练任务要求指定型号，平台怎样选卡？用 20 分钟区分型号不匹配与单机放不下两种故障。

预建 tenant-a。两种 Flavor 和队列由你创建。

**实验环境** · 两个真实节点运行 Kubernetes、KWOK 和 Kueue。8 个虚拟节点共声明 64 张模拟 GPU，虚拟节点上的 Pod 不执行容器。

```text
nodeLabels → ResourceFlavor
Workload → assigned flavor → Pod node
```
