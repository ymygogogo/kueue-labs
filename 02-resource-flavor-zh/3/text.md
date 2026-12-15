每种 Flavor 获得 16 卡配额。两个 Job 各申请两卡，用选择器指定产品。预期 podSetAssignments 分别为 gpu-a100 和 gpu-h100，Pod 各自绑定到对应型号。

**dual**

```yaml
apiVersion: kueue.x-k8s.io/v1beta2
kind: ClusterQueue
metadata:
  name: tenant-a-cq
spec:
  namespaceSelector:
    matchLabels:
      labs.kueue.dev/tenant: tenant-a
  resourceGroups:
    - coveredResources: [cpu, memory, nvidia.com/gpu]
      flavors:
        - name: gpu-a100
          resources:
            - name: cpu
              nominalQuota: "128"
            - name: memory
              nominalQuota: 1Ti
            - name: nvidia.com/gpu
              nominalQuota: "16"
        - name: gpu-h100
          resources:
            - name: cpu
              nominalQuota: "128"
            - name: memory
              nominalQuota: 1Ti
            - name: nvidia.com/gpu
              nominalQuota: "16"
```

**lq-a**

```yaml
apiVersion: kueue.x-k8s.io/v1beta2
kind: LocalQueue
metadata:
  name: default
  namespace: tenant-a
spec:
  clusterQueue: tenant-a-cq
```

**on-a**

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: on-a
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
            requests: {cpu: "4", memory: 32Gi, nvidia.com/gpu: "2"}
            limits: {cpu: "4", memory: 32Gi, nvidia.com/gpu: "2"}
```

**on-h**

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: on-h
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
        nvidia.com/gpu.product: NVIDIA-H100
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
            requests: {cpu: "4", memory: 32Gi, nvidia.com/gpu: "2"}
            limits: {cpu: "4", memory: 32Gi, nvidia.com/gpu: "2"}
```

```
kubectl apply -f /opt/kueue-labs/resources/dual.yaml
kubectl apply -f /opt/kueue-labs/resources/lq-a.yaml
kubectl apply -f /opt/kueue-labs/resources/on-a.yaml
kubectl apply -f /opt/kueue-labs/resources/on-h.yaml
kubectl get workloads -n tenant-a -o yaml
lab jobs
lab gpu
```{{exec}}

**预期结果**

> on-a 在 A100，on-h 在 H100，共绑定 4 卡。

**排查建议**

检查 LocalQueue，对照 Pod 容忍条件与节点污点。

`lab check 3`{{exec}}
