<p align="center"><a href="https://killercoda.com/ymygogogo/scenario/03-cluster-queue">English</a> | <strong>中文</strong></p>

用 20 分钟在集群仍有空闲卡时控制团队算力预算。

准备 tenant-a 和 gpu-a100，亲手创建 ClusterQueue。

**实验环境** · 两个真实节点运行 Kubernetes、KWOK 和 Kueue。8 个虚拟节点共声明 64 张模拟 GPU，虚拟节点上的 Pod 不执行容器。

```text
6 + 4 > 8 → WaitingForQuota
6 + 4 ≤ 16 → Admitted
```
