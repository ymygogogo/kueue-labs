只把 GPU nominalQuota 提到 16。Kueue 自动重试 four，预期两个 Pod 都在运行，合计占用 10 卡。

**expanded**

```yaml
apiVersion: kueue.x-k8s.io/v1beta2
kind: ClusterQueue
metadata:
  name: tenant-a-cq
spec:
  namespaceSelector:
    matchLabels:
      labs.kueue.dev/tenant: tenant-a
  resourceGroups:
    - coveredResources: [cpu, memory, nvidia.com/gpu]
      flavors:
        - name: gpu-a100
          resources:
            - name: cpu
              nominalQuota: "128"
            - name: memory
              nominalQuota: 1Ti
            - name: nvidia.com/gpu
              nominalQuota: "16"
```

```
kubectl apply -f /opt/kueue-labs/resources/expanded.yaml
lab jobs
lab status
```{{exec}}

**预期结果**

> 两个任务都在运行，已用 10/16 卡。

**排查建议**

先检查 generation 和条件，无需重复提交任务。

`lab check 4`{{exec}}
