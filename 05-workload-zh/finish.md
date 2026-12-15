## 实验完成 · 05

用 UID 关联重试记录，分别核查准入、调度和完成。模拟成功仅能验证控制器行为。

- ✓ Job UID 与 Workload 的 ownerReferences 中的 UID 一致。
- ✓ Admitted=True，suspend=false，预留 8 卡。
- ✓ Pod 成功退出，Job 为 Complete，Workload 为 Finished，用量归零。

## 思考题

- 为什么排查同名重建任务时必须核对 UID？
- 哪个完成条件提示配额已释放？用哪个计数器复核？

[返回课程目录](https://killercoda.com/ymygogogo)

---

[快速入门](https://kueue.sigs.k8s.io/v0.21/docs/getting-started/quick-start/) · [KWOK](https://kwok.sigs.k8s.io/) · [API](https://kueue.sigs.k8s.io/docs/reference/kueue.v1beta2/)
