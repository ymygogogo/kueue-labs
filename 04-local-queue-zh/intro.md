<p align="center"><a href="https://killercoda.com/ymygogogo/scenario/04-local-queue">English</a> | <strong>中文</strong></p>

用 20 分钟给两个团队提供同名提交入口，定位租户路由故障。

预设两种型号和各 16 卡的独立集群队列，亲手创建命名空间及 LocalQueue。

**实验环境** · 两个真实节点运行 Kubernetes、KWOK 和 Kueue。8 个虚拟节点共声明 64 张模拟 GPU，虚拟节点上的 Pod 不执行容器。

```text
tenant-a/default → tenant-a-cq → A100
tenant-b/default → tenant-b-cq → H100
```
