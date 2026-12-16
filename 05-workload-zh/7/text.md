## 验证四卡获准

核对原 UID 和两个条件。状态变化可能很快，不一定能看到中间态。

```
lab check 7
lab trace train-a-02 -n tenant-a
lab quota
```{{exec}}

**预期结果**

> UID 未变，reserved 和 admitted 均为 True，USED 为 4。

没有额外 AdmissionCheck 时，预留成功后可直接准入。

**排查建议**

确认首个 Workload 已结束。
