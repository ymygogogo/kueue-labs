集群有 32 张 A100，团队只能使用 8 张。ClusterQueue 将 CPU、内存和 GPU 归到同一种 Flavor 下。namespaceSelector 决定哪些命名空间能使用这份预算。

**pool**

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
              nominalQuota: "8"
```

```
kubectl apply -f /opt/kueue-labs/resources/pool.yaml
kubectl describe clusterqueue tenant-a-cq
```{{exec}}

**预期结果**

> tenant-a-cq 为 Active=True，GPU nominalQuota 为 8。

**排查建议**

检查 Active 条件的 message，核对 gpu-a100 是否存在。

`lab check 4`{{exec}}
