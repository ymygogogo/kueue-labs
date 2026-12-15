不进队列的 Pod 用 hostname 锁定 gpu-a100-01，toleration 允许它落到带污点的节点。预期 Running，该节点被请求 8 卡。调度器完成绑定，KWOK 上报状态，sleep 不会实际执行。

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

**预期结果**

> full 绑定 gpu-a100-01，状态 Running，FREE 为 0。

**排查建议**

用 kubectl describe pod full 区分选择器和污点问题。

`lab check 2`{{exec}}
