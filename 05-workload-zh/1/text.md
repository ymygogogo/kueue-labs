提交带队列标签的暂停 Job。Kueue 创建 Workload，其 ownerReferences 中的 UID 等于 Job UID。首次查询时可能已经完成准入。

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
kubectl get job train -n tenant-a -o jsonpath='{.metadata.uid}{"\n"}'
kubectl get workloads -n tenant-a -o json | jq '.items[].metadata.ownerReferences'
```{{exec}}

**预期结果**

> Job UID 与 Workload 的 ownerReferences 中的 UID 一致。

**排查建议**

若 Workload 仍在创建，重复查询命令。

`lab check 1`{{exec}}
