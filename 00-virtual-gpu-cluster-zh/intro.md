<p align="center"><a href="https://killercoda.com/ymygogogo/scenario/00-virtual-gpu-cluster">English</a> | <strong>中文</strong></p>

两台机器如何验证 64 卡平台的调度策略？用 25 分钟观察真实的调度决策和模拟的 Pod 状态变化。

安装 KWOK、Stage、虚拟节点和 Kueue。先测试普通 Pod，再亲手创建队列。

**实验环境** · 两个真实节点运行 Kubernetes、KWOK 和 Kueue。8 个虚拟节点共声明 64 张模拟 GPU，虚拟节点上的 Pod 不执行容器。

```text
Node Ready → PodScheduled → KWOK Running
```
