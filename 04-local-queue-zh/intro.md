<p align="center"><a href="https://killercoda.com/kueue/scenario/04-local-queue">English</a> | <strong>中文</strong></p>

两个团队都向 default 提交，为什么会落到不同型号？用 20 分钟复现并修复租户标签错误。

预先准备两个八卡队列。A 使用 A100，B 使用 H100。命名空间和入口由你创建。

**实验环境** · 两个真实节点运行 Kubernetes、KWOK 和 Kueue。8 个虚拟节点共声明 64 张模拟 GPU，虚拟节点上的 Pod 不执行容器。

```text
tenant-a/default → tenant-a-cq → A100
tenant-b/default → tenant-b-cq → H100
```
