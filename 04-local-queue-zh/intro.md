<p align="center"><a href="https://killercoda.com/kueue/scenario/04-local-queue">English</a> | <strong>中文</strong></p>

两队都要求用 default 提交训练，后端各自管理。用约 20 分钟交付入口，再修复一次租户标签事故。

预先准备两个八卡队列。A 使用 A100，B 使用 H100。命名空间和入口由你创建。

**实验环境** · 两个真实节点运行 Kubernetes、KWOK 和 Kueue。8 个虚拟节点共声明 64 张模拟 GPU，虚拟节点上的 Pod 不执行容器。

```text
tenant-a/default → A100 × 8
tenant-b/default → H100 × 8
```
