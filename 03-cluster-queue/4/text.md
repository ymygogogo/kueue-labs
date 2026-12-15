Update the same object to 800m. Expect 600m in use without resubmission.

**Troubleshooting**

Inspect conditions and flavorsUsage with lab inspect queues.

**expand**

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
              nominalQuota: 800m
            - name: memory
              nominalQuota: 128Mi
```

```
kubectl apply -f /opt/kueue-labs/resources/expand.yaml
kubectl -n tenant-a get jobs,workloads.kueue.x-k8s.io,pods
kubectl describe clusterqueue tenant-a-cq
```{{exec}}

`lab check 4`{{exec}}
