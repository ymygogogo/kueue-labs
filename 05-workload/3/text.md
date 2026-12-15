Job 控制器创建 Pod，调度器选节点。预期 Running，日志 Training。容器等待结束信号，便于慢慢观察。

<details>
<summary>English</summary>

The Job controller creates a Pod and the scheduler binds it. Expect Running and a Training log. The container waits for your completion signal.

</details>

```
kubectl -n tenant-a get pods -o wide
kubectl -n tenant-a logs job/training
kubectl -n tenant-a get events --sort-by=.metadata.creationTimestamp
```{{exec}}

### 验证与排查 / Check and troubleshoot

`lab check 3`{{exec}}

检查 kubectl -n tenant-a describe pods。

<details>
<summary>English</summary>

Inspect kubectl -n tenant-a describe pods.

</details>
