The default LocalQueue routes six to tenant-a-cq. Expect 6 in both flavorsReservation and flavorsUsage after admission. The queue has 2 cards left.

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

**six**

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: six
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
            requests: {cpu: "12", memory: 96Gi, nvidia.com/gpu: "6"}
            limits: {cpu: "12", memory: 96Gi, nvidia.com/gpu: "6"}
```

```
kubectl apply -f /opt/kueue-labs/resources/lq-a.yaml
kubectl apply -f /opt/kueue-labs/resources/six.yaml
lab jobs
lab status
```{{exec}}

**Expected result**

> six → Admitted=True · 6 reserved · 6 used

**Troubleshooting**

Inspect lab queues and check the namespace label.

`lab check 2`{{exec}}
