The queue-name label selects default. Starting with suspend=true lets Kueue check quota before the Job controller creates a Pod. The GPU request and limit match. Watch for a Workload owned by train.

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

**Expected result**

> A Workload owned by train appears in the default queue.

**Troubleshooting**

If the first read is empty, repeat only the get commands. Check the queue label and namespace.

`lab check 6`{{exec}}
