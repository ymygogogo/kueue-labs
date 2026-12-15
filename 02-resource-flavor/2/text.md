<details name="language">
<summary>简体中文</summary>

nodeLabels 定义要注入的选择条件。预期 gpu-a100 指向 a100。

**排查建议**

检查键名拼写。

</details>

<details name="language" open>
<summary>English</summary>

nodeLabels defines the selector to inject. Expect gpu-a100 to reference a100.

**Troubleshooting**

Check label spelling.

</details>


**gpu**

```yaml
apiVersion: kueue.x-k8s.io/v1beta2
kind: ResourceFlavor
metadata:
  name: gpu-a100
spec:
  nodeLabels:
    labs.kueue.dev/accelerator: a100
```

```
kubectl apply -f /opt/kueue-labs/resources/gpu.yaml
kubectl get resourceflavor gpu-a100 -o yaml
```{{exec}}

`lab check 2`{{exec}}
