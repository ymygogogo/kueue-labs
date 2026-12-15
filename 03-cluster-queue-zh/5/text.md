触发 six 的完成 Stage，真实 Job 控制器记录成功。队列用量降至 4，four 继续运行。

```
lab job complete six -n tenant-a
kubectl wait -n tenant-a job/six --for=condition=Complete --timeout=90s
lab status
```{{exec}}

**预期结果**

> six 已完成，four 仍在运行，已用 4/16 卡。

**排查建议**

检查 lab inspect stages 及 Workload 的 Finished 条件。

`lab check 5`{{exec}}
