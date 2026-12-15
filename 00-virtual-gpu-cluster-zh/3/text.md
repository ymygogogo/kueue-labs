其余节点还有 56 卡，但 extra 只能选择已满的节点。预期 Pending，FailedScheduling 事件中出现 Insufficient nvidia.com/gpu。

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

**预期结果**

> extra 为 Pending，原因 Unschedulable，其他节点合计仍空闲 56 卡。

**排查建议**

等首次调度后再看 describe，核对两个 Pod 的 hostname。

`lab check 3`{{exec}}
