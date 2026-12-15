queue-name 标签选择 default。初始 suspend=true 让 Kueue 先检查配额，再由 Job 控制器创建 Pod。GPU 的请求量与上限相同。找出归属 train 的 Workload。

**train**

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: train
  namespace: tenant-a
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
            requests: {cpu: "16", memory: 128Gi, nvidia.com/gpu: "8"}
            limits: {cpu: "16", memory: 128Gi, nvidia.com/gpu: "8"}
```

```
kubectl apply -f /opt/kueue-labs/resources/train.yaml
kubectl get job train -n tenant-a
kubectl get workloads -n tenant-a
```{{exec}}

**预期结果**

> default 队列出现归属 train 的 Workload。

**排查建议**

首次查询为空时只需重跑查询，核对队列标签与命名空间。

`lab check 6`{{exec}}
