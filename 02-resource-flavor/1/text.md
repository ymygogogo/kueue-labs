唯一 Worker 模拟 A100。预期只有一个 a100 标签。

<details>
<summary>English</summary>

Expect exactly one worker labeled a100.

</details>

```
worker=$(kubectl get nodes -l '!node-role.kubernetes.io/control-plane' -o name)
kubectl label "$worker" labs.kueue.dev/accelerator=a100 --overwrite
kubectl get nodes -L labs.kueue.dev/accelerator
```{{exec}}

### 验证与排查 / Check and troubleshoot

`lab check 1`{{exec}}

检查节点角色。

<details>
<summary>English</summary>

Check node roles.

</details>
