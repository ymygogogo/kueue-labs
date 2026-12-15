<details name="language">
<summary>简体中文</summary>

恢复标签，不重建 Job。预期调度器重试后两个 Pod 都运行。

**排查建议**

查看镜像拉取和节点容量。

</details>

<details name="language" open>
<summary>English</summary>

Restore the label without replacing the Job. Expect both Pods running after a scheduling retry.

**Troubleshooting**

Check image pulls and node capacity.

</details>


```
worker=$(kubectl get nodes -l '!node-role.kubernetes.io/control-plane' -o name)
kubectl label "$worker" labs.kueue.dev/accelerator=a100 --overwrite
kubectl -n tenant-a get pods -o wide
```{{exec}}

`lab check 5`{{exec}}
