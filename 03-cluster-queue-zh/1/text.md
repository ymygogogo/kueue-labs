namespaceSelector 匹配 tenant-a。资源组在同一 Flavor 下核算 CPU、内存与 GPU。预期 Active，GPU nominalQuota 为 8。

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

> tenant-a-cq 已激活，GPU 配额为 8。

**排查建议**

查看 Active 条件和 Flavor 名称。

`lab check 1`{{exec}}
