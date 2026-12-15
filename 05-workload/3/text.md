<details name="language">
<summary>简体中文</summary>

Job 控制器创建 Pod，调度器选节点。预期 Running，日志 Training。容器等待结束信号，便于慢慢观察。

**排查建议**

检查 kubectl -n tenant-a describe pods。

</details>

<details name="language" open>
<summary>English</summary>

The Job controller creates a Pod and the scheduler binds it. Expect Running and a Training log. The container waits for your completion signal.

**Troubleshooting**

Inspect kubectl -n tenant-a describe pods.

</details>


```
kubectl -n tenant-a get pods -o wide
kubectl -n tenant-a logs job/training
kubectl -n tenant-a get events --sort-by=.metadata.creationTimestamp
```{{exec}}

`lab check 3`{{exec}}
