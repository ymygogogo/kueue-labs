The hostname selector pins this unqueued Pod to gpu-a100-01. Its toleration allows placement. Expect Running and 8 GPUs requested on that node. The scheduler binds the Pod and KWOK reports its state without starting sleep.

**full**

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: full
  namespace: default
spec:
  restartPolicy: Never
  nodeSelector:
    labs.kueue.dev/node-type: virtual-gpu
    kubernetes.io/hostname: gpu-a100-01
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
kubectl apply -f /opt/kueue-labs/resources/full.yaml
kubectl get pod full -o wide
lab gpu
```{{exec}}

**Expected result**

> full → gpu-a100-01 · Running · FREE 0

**Troubleshooting**

Inspect kubectl describe pod full for selector or taint failures.

`lab check 2`{{exec}}
