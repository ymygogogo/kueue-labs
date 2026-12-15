resourceGroups maps CPU and memory to standard. With 16Mi per Job, the 128Mi budget keeps CPU as the bottleneck. namespaceSelector restricts tenants. Expect Active=True and 500m nominal quota.

**Troubleshooting**

Inspect conditions and flavorsUsage with lab inspect queues.

**cq-a**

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
    - coveredResources: [cpu, memory]
      flavors:
        - name: standard
          resources:
            - name: cpu
              nominalQuota: 500m
            - name: memory
              nominalQuota: 128Mi
```

```
kubectl apply -f /opt/kueue-labs/resources/cq-a.yaml
kubectl describe clusterqueue tenant-a-cq
```{{exec}}

`lab check 1`{{exec}}
