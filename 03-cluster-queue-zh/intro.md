<p align="center"><a href="https://killercoda.com/kueue/scenario/03-cluster-queue">English</a> | <strong>中文</strong></p>

不停止正在运行的任务，怎样让等待中的任务启动？用 20 分钟验证配额扩缩容。

预建 tenant-a 和 gpu-a100。由你控制配额。

**实验环境** · 两个真实节点运行 Kubernetes、KWOK 和 Kueue。8 个虚拟节点共声明 64 张模拟 GPU，虚拟节点上的 Pod 不执行容器。

```text
6 + 4 > 8 → WaitingForQuota
6 + 4 ≤ 16 → Admitted
```
