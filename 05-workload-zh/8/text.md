## 检查恢复后的 Job

谁选定了 GPU 型号？先看恢复后的 Job 模板。

**用 kubectl 观察**

```
kubectl get job train-a-02 -n tenant-a -o json | jq '.spec | {suspend, selector:.template.spec.nodeSelector}'
```{{exec}}

**预期结果**

> suspend 为 false，选择器包含 NVIDIA-A100。

Kueue 恢复 Job 时将分配的 Flavor 标签写入模板。

**验证**

```
lab check 8
```{{exec}}

**排查建议**

对照 kubectl get resourceflavor gpu-a100 -o yaml。
