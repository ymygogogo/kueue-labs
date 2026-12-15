<details>
<summary>简体中文</summary>

唯一 Worker 模拟 A100。预期只有一个 a100 标签。

**排查建议**

检查节点角色。

</details>

Expect exactly one worker labeled a100.

**Troubleshooting**

Check node roles.

```
worker=$(kubectl get nodes -l '!node-role.kubernetes.io/control-plane' -o name)
kubectl label "$worker" labs.kueue.dev/accelerator=a100 --overwrite
kubectl get nodes -L labs.kueue.dev/accelerator
```{{exec}}

`lab check 1`{{exec}}
