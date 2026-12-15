4 卡超过剩余 2 卡。预期 WaitingForQuota，four 保持暂停且没有 Pod。增加空闲节点不会改变队列预算。

**four**

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: four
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
            requests: {cpu: "8", memory: 64Gi, nvidia.com/gpu: "4"}
            limits: {cpu: "8", memory: 64Gi, nvidia.com/gpu: "4"}
```

```
kubectl apply -f /opt/kueue-labs/resources/four.yaml
kubectl describe workloads -n tenant-a
lab gpu
```{{exec}}

**预期结果**

> four 等待配额，剩余 2 卡。

**排查建议**

若已经出现 Pod，核对当前配额及 six 是否还占有预留。

`lab check 3`{{exec}}
