## 实验完成 · 02

先读 Workload 的原因。已准入就沿 PodScheduled 查到实际节点。下一章限制团队总用量。

- ✓ 分配 gpu-a100，A100 用量升至 4，H100 保持 2。
- ✓ 原因 NoMatchingFlavor，没有 Pod，总用量仍为 6。
- ✓ 新任务在 A100 运行，总用量升至 8。
- ✓ 已准入，Pod 却处于 Pending，原因 Insufficient nvidia.com/gpu。准入 17 卡，绑定 8 卡。

## 生产环境怎么查

用 `kubectl get resourceflavors.kueue.x-k8s.io -o yaml` 对照原始约束。准入后用 `kubectl describe pods -n tenant-a -l batch.kubernetes.io/job-name=train-large` 查调度证据。

## 思考题

- V100 请求为什么没有 Pod？
- 提高配额能让单机放下 9 卡吗？

**[下一章 → 03 集群队列 ClusterQueue](https://killercoda.com/kueue/scenario/03-cluster-queue-zh)**

下一章会打开独立集群，请在新环境中安装该章依赖。

[返回课程目录](https://killercoda.com/kueue)

---

[快速入门](https://kueue.sigs.k8s.io/v0.21/docs/getting-started/quick-start/) · [KWOK](https://kwok.sigs.k8s.io/) · [API](https://kueue.sigs.k8s.io/docs/reference/kueue.v1beta2/)
