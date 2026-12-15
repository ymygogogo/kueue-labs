撤回 nine，再提交一个八卡 Job。队列优先尝试列表中的 gpu-a100。保留前两个任务，再次对照准入用量与节点请求量。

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
kubectl delete job nine -n tenant-a --ignore-not-found --cascade=foreground --timeout=90s
kubectl apply -f /opt/kueue-labs/resources/train.yaml
kubectl get pods,workloads -n tenant-a -o wide
lab gpu
```{{exec}}

**预期结果**

> train 在 A100 上运行。准入用量与已绑定量都为 12 卡。

**排查建议**

等待旧 Workload 消失，检查是否仍有整台 A100 空闲。

`lab check 5`{{exec}}
