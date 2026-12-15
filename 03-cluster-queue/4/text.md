更新同一对象到 800m。预期无需重提 Job，两个任务合计使用 600m。

<details>
<summary>English</summary>

Update the same object to 800m. Expect 600m in use without resubmission.

</details>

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

### 验证与排查 / Check and troubleshoot

`lab check 4`{{exec}}

检查 lab inspect queues 的 Conditions 与 flavorsUsage。

<details>
<summary>English</summary>

Inspect conditions and flavorsUsage with lab inspect queues.

</details>
