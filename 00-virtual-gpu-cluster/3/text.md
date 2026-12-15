Even with 56 GPUs free elsewhere, the extra Pod can only use the full node. Expect Pending and FailedScheduling with Insufficient nvidia.com/gpu.

**extra**

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: extra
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
        requests: {cpu: "2", memory: 16Gi, nvidia.com/gpu: "1"}
        limits: {cpu: "2", memory: 16Gi, nvidia.com/gpu: "1"}
```

```
kubectl apply -f /opt/kueue-labs/resources/extra.yaml
kubectl describe pod extra
```{{exec}}

**Expected result**

> extra → Pending · Unschedulable · 56 GPUs free elsewhere

**Troubleshooting**

Repeat describe after the first scheduling attempt. Check the hostname on both Pods.

`lab check 3`{{exec}}
