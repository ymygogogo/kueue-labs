Submit a suspended Job with the queue label. Kueue creates a Workload whose ownerReferences UID equals the Job UID. Admission can happen before the first read.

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

**Expected result**

> Job UID matches the UID of the Workload owner.

**Troubleshooting**

Repeat the get commands if the Workload is still being created.

`lab check 1`{{exec}}
