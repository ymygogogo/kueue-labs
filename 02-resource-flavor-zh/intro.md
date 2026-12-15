<p align="center"><a href="https://killercoda.com/ymygogogo/scenario/02-resource-flavor">English</a> | <strong>中文</strong></p>

平台显示任务已准入，训练却迟迟没开始。用 20 分钟对照两种 GPU 型号，找出单机瓶颈并修正请求。

准备 tenant-a，练习中配置两种 Flavor 和配额。

**实验环境** · 两个真实节点运行 Kubernetes、KWOK 和 Kueue。8 个虚拟节点共声明 64 张模拟 GPU，虚拟节点上的 Pod 不执行容器。

```text
nodeLabels → Flavor → admission
Pod → node capacity → binding
```
