nodeLabels 定义要注入的选择条件。预期 gpu-a100 指向 a100。

<details>
<summary>English</summary>

nodeLabels defines the selector to inject. Expect gpu-a100 to reference a100.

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

### 验证与排查 / Check and troubleshoot

`lab check 2`{{exec}}

检查键名拼写。

<details>
<summary>English</summary>

Check label spelling.

</details>
