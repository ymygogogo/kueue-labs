<p align="center"><a href="https://killercoda.com/kueue/scenario/02-resource-flavor">English</a> | <strong>中文</strong></p>

推理组需要 H100，训练组优先 A100。用约 25 分钟交付按型号分配额度的资源池，定位两类看似相同的等待。

预建 tenant-a。两种 Flavor 和队列由你创建。

**实验环境** · 两个真实节点运行 Kubernetes、KWOK 和 Kueue。8 个虚拟节点共声明 64 张模拟 GPU，虚拟节点上的 Pod 不执行容器。

```text
A100 × 4 nodes → quota 16
H100 × 4 nodes → quota 16
Each node → 8 GPU
```
