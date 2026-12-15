The namespaceSelector matches tenant-a. The resource group accounts for CPU, memory and GPUs under one flavor. Expect Active with nominalQuota 8 for GPUs.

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

**Expected result**

> tenant-a-cq → Active=True · GPU quota 8

**Troubleshooting**

Inspect Active conditions and check the flavor name.

`lab check 1`{{exec}}
