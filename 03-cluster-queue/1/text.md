<details name="language">
<summary>简体中文</summary>

resourceGroups 将 CPU 和内存关联到 standard。每个任务还需 16Mi 内存，128Mi 池让 CPU 成为本实验瓶颈。namespaceSelector 限制租户。预期 Active=True，nominalQuota 为 500m。

**排查建议**

检查 lab inspect queues 的 Conditions 与 flavorsUsage。

</details>

<details name="language" open>
<summary>English</summary>

resourceGroups maps CPU and memory to standard. With 16Mi per Job, the 128Mi budget keeps CPU as the bottleneck. namespaceSelector restricts tenants. Expect Active=True and 500m nominal quota.

**Troubleshooting**

Inspect conditions and flavorsUsage with lab inspect queues.

</details>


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
