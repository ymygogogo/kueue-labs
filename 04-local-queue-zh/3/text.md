修改命名空间标签，使其不再匹配 tenant-b-cq。已运行的 Job 保留准入。即便配额充足，新的一卡请求也会显示 Misconfigured。

**test-b**

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: test-b
  namespace: tenant-b
  labels:
    kueue.x-k8s.io/queue-name: default
spec:
  suspend: true
  template:
    metadata:
      labels:
        labs.kueue.dev/simulation: gpu-job
        labs.kueue.dev/action: hold
    spec:
      restartPolicy: Never
      nodeSelector:
        labs.kueue.dev/node-type: virtual-gpu
      tolerations:
        - key: kwok.x-k8s.io/node
          operator: Equal
          value: fake
          effect: NoSchedule
      containers:
        - name: train
          image: busybox:1.37.0
          command: ["sleep", "3600"]
          resources:
            requests: {cpu: "2", memory: 16Gi, nvidia.com/gpu: "1"}
            limits: {cpu: "2", memory: 16Gi, nvidia.com/gpu: "1"}
```

```
kubectl label ns tenant-b labs.kueue.dev/tenant=blocked --overwrite
kubectl apply -f /opt/kueue-labs/resources/test-b.yaml
kubectl describe workloads -n tenant-b
```{{exec}}

**预期结果**

> test-b 显示 Misconfigured，train-b 继续运行。

**排查建议**

读取 QuotaReserved 原因，用 kubectl get ns --show-labels 对照 namespaceSelector。

`lab check 3`{{exec}}
