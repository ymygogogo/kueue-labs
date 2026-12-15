A100 池还剩 14 卡。单 Pod 申请 9 卡能通过准入，但单机放不下。预期 Pod 为 Pending，事件出现 Insufficient nvidia.com/gpu。对照队列已用的 13 卡与已绑定的 4 卡。

**nine**

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: nine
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
        nvidia.com/gpu.product: NVIDIA-A100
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
            requests: {cpu: "18", memory: 144Gi, nvidia.com/gpu: "9"}
            limits: {cpu: "18", memory: 144Gi, nvidia.com/gpu: "9"}
```

```
kubectl apply -f /opt/kueue-labs/resources/nine.yaml
kubectl get workloads -n tenant-a
kubectl describe pods -n tenant-a -l job-name=nine
lab status
```{{exec}}

**预期结果**

> nine 已准入，Pod 仍为 Pending。准入用量 13 卡，实际绑定 4 卡。

**排查建议**

Pod 出现后再次执行 describe。若 Job 暂停，先看 Workload 条件。

`lab check 4`{{exec}}
