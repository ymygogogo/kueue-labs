<details name="language">
<summary>简体中文</summary>

为 gpu-a100 配置 500m 配额，default 指向该池。提交 200m，预期 Pod 在 Worker 运行。

**排查建议**

查看 Pod 事件。

</details>

<details name="language" open>
<summary>English</summary>

Route default to a 500m gpu-a100 pool. Submit 200m and expect a running Pod on the worker.

**Troubleshooting**

Inspect Pod events.

</details>


**cq-gpu**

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
        - name: gpu-a100
          resources:
            - name: cpu
              nominalQuota: 500m
            - name: memory
              nominalQuota: 128Mi
```

**lq-a**

```yaml
apiVersion: kueue.x-k8s.io/v1beta2
kind: LocalQueue
metadata:
  name: default
  namespace: tenant-a
spec:
  clusterQueue: tenant-a-cq
```

**training**

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  namespace: tenant-a
  name: training
  labels:
    kueue.x-k8s.io/queue-name: default
spec:
  suspend: true
  template:
    spec:
      restartPolicy: Never
      containers:
        - name: train
          image: busybox:1.37.0
          command: ["sh", "-c", "echo Training; until test -e /tmp/done; do sleep 1; done; echo Complete"]
          resources:
            requests: {cpu: 200m, memory: 16Mi}
            limits: {cpu: 200m, memory: 32Mi}
```

```
kubectl apply -f /opt/kueue-labs/resources/cq-gpu.yaml
kubectl apply -f /opt/kueue-labs/resources/lq-a.yaml
kubectl apply -f /opt/kueue-labs/resources/training.yaml
kubectl -n tenant-a get workloads.kueue.x-k8s.io,pods -o wide
```{{exec}}

`lab check 3`{{exec}}
