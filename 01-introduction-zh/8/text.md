另一位工程师还需要 4 卡。虽然集群仍有空闲卡，团队的 8 卡额度已全部占用。先猜猜是否会创建第二个 Pod。记下 four 的 UID，稍后核对是否为同一个任务。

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
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPENDED:.spec.suspend
kubectl describe workloads -n tenant-a
kubectl get pods -n tenant-a
lab gpu
```{{exec}}

**预期结果**

> four 的 suspend=true，原因 WaitingForQuota，没有对应 Pod。团队用量仍为 8/8。

**排查建议**

如果 four 直接启动，检查 train 是否仍在运行，以及 nominalQuota 是否为 8。

`lab check 8`{{exec}}
