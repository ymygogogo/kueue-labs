The cluster has 32 A100 GPUs. Give one team eight. The ClusterQueue groups CPU, memory and GPU under the same flavor. Its namespaceSelector limits which namespaces can use the budget.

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

> tenant-a-cq → Active=True · nominalQuota 8

**Troubleshooting**

Read the Active condition and verify that gpu-a100 exists.

`lab check 4`{{exec}}
