Raise only GPU nominalQuota to 16. Kueue retries four automatically. Expect two running Pods and 10 GPUs in use.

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

**Expected result**

> six + four → Running · 10 of 16 used

**Troubleshooting**

Compare generation and conditions before submitting any new job.

`lab check 4`{{exec}}
