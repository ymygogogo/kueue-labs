## 实验完成 · 01

提交后要查看 API 中保存的 Job。默认队列会改变管理范围。下一章验证不同 GPU 型号如何匹配。

- ✓ API 返回 true，试提交没有落库。
- ✓ Pod 为 Running，没有对应 Workload 和队列，A 用量为 0。
- ✓ API 自动补上 queue-name=default。任务因 WaitingForQuota 暂停，没有 Pod。
- ✓ 准入成功，暂停解除，Pod 为 Running，队列用量为 4。

## 生产环境怎么查

先查 `kubectl get job -n tenant-a train-default -o yaml`，再查 `kubectl get cm -n kueue-system kueue-manager-config -o yaml`。把维护命名空间纳入管理前核对作用范围、集成、默认填充和无队列策略。

## 思考题

- 未写队列标签的 Job 怎么也会占用配额？
- 获得准入后，谁创建 Pod？

**[下一章 → 02 资源类型 ResourceFlavor](https://killercoda.com/kueue/scenario/02-resource-flavor-zh)**

下一章会打开独立集群，请在新环境中安装该章依赖。

[返回课程目录](https://killercoda.com/kueue)

---

[快速入门](https://kueue.sigs.k8s.io/v0.21/docs/getting-started/quick-start/) · [KWOK](https://kwok.sigs.k8s.io/) · [API](https://kueue.sigs.k8s.io/docs/reference/kueue.v1beta2/)
