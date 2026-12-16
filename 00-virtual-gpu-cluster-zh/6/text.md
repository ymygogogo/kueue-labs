## 原来排队的任务恢复了吗？

对照之前记下的 UID，等检查通过后再读两队的用量。

```
lab check 6
lab trace train-a-02 -n tenant-a
lab jobs
```{{exec}}

**预期结果**

> UID 没变，suspended=false，两个团队各用 4/8。

原任务自动恢复，全程没有重新提交。控制器完成协调后，A 从占用 8 卡变为占用 4 卡。

**排查建议**

核对原 Job UID 与当前 Workload 的 owner，避免重建任务。
