Withdraw nine, then submit an eight-GPU Job. The ClusterQueue tries gpu-a100 first. With the other two Jobs still running, compare admitted usage and bound requests again.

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

**Expected result**

> train → Running on A100 · 12 admitted and 12 bound

**Troubleshooting**

Wait for the old Workload to disappear and check that an A100 node still has eight free GPUs.

`lab check 5`{{exec}}
