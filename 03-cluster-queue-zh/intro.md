<p align="center"><a href="https://killercoda.com/kueue/scenario/03-cluster-queue">English</a> | <strong>中文</strong></p>

团队 A 需要八张 A100 的并发上限。训练高峰临时扩容，不能让研发重交任务。用约 25 分钟交付、诊断并回收额度。

预建 tenant-a 和 gpu-a100。由你控制配额。

**实验环境** · 两个真实节点运行 Kubernetes、KWOK 和 Kueue。8 个虚拟节点共声明 64 张模拟 GPU，虚拟节点上的 Pod 不执行容器。

```text
tenant-a/default → tenant-a-cq
  gpu-a100 · 128 CPU · 1 TiB · 8 GPU
```
