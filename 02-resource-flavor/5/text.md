恢复标签，不重建 Job。预期调度器重试后两个 Pod 都运行。

<details>
<summary>English</summary>

Restore the label without replacing the Job. Expect both Pods running after a scheduling retry.

</details>

```
worker=$(kubectl get nodes -l '!node-role.kubernetes.io/control-plane' -o name)
kubectl label "$worker" labs.kueue.dev/accelerator=a100 --overwrite
kubectl -n tenant-a get pods -o wide
```{{exec}}

### 验证与排查 / Check and troubleshoot

`lab check 5`{{exec}}

查看镜像拉取和节点容量。

<details>
<summary>English</summary>

Check image pulls and node capacity.

</details>
