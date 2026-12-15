The A100 pool has 14 cards left. A single request for 9 fits its quota and becomes Admitted. No individual node has 9 GPUs. Expect Pending and an Insufficient nvidia.com/gpu event. Compare 13 GPUs of queue usage with 4 bound GPUs.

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

**Expected result**

> nine → Admitted=True · Pod Pending · 13 admitted vs 4 bound

**Troubleshooting**

Repeat describe when the Pod appears. For a suspended Job inspect Workload conditions first.

`lab check 4`{{exec}}
