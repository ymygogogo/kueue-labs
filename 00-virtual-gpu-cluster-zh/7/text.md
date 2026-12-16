## 归还两队的额度

结束两个剩余任务。先核对 RESERVED 和 USED，再看 GPU 汇总行。

```
lab job complete train-a-02 -n tenant-a
lab job complete train-b-01 -n tenant-b
lab check 7
lab summary
```{{exec}}

**预期结果**

> 三个任务全部完成，两队均为 0/8，集群空闲 64 卡。

已完成的记录仍可用于排障，已结束的 Pod 不再占用节点请求量。

**排查建议**

用 lab summary 对照两个命名空间的 Job 和 Workload。
