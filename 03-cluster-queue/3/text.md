Four exceeds the two remaining cards. Expect WaitingForQuota, a suspended Job and no Pod for four. Idle nodes cannot change the queue budget.

**four**

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: four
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
            requests: {cpu: "8", memory: 64Gi, nvidia.com/gpu: "4"}
            limits: {cpu: "8", memory: 64Gi, nvidia.com/gpu: "4"}
```

```
kubectl apply -f /opt/kueue-labs/resources/four.yaml
kubectl describe workloads -n tenant-a
lab gpu
```{{exec}}

**Expected result**

> four → WaitingForQuota · 2 cards left

**Troubleshooting**

If a Pod appears check the active quota and whether six still holds a reservation.

`lab check 3`{{exec}}
