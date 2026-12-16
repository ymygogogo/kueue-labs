## 归还六卡

只结束较大的任务，比较配额和实际用量。

```
lab job complete train-six -n tenant-a
lab check 7
lab quota
lab jobs
```{{exec}}

**预期结果**

> 总额度 16，已用 4，剩余 12。

完成任务释放预留，配置的名义配额保持不变。

**排查建议**

检查六卡 Workload 的 Finished。
