200m remains, below 300m. Expect a suspended second Job. Missing Pods alone cannot explain why.

**Troubleshooting**

Inspect conditions and flavorsUsage with lab inspect queues.

**second**

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  namespace: tenant-a
  name: second
  labels:
    kueue.x-k8s.io/queue-name: default
spec:
  suspend: true
  template:
    spec:
      restartPolicy: Never
      containers:
        - name: train
          image: busybox:1.37.0
          command: ["sh", "-c", "echo Training; until test -e /tmp/done; do sleep 1; done; echo Complete"]
          resources:
            requests: {cpu: 300m, memory: 16Mi}
            limits: {cpu: 300m, memory: 32Mi}
```

```
kubectl apply -f /opt/kueue-labs/resources/second.yaml
kubectl -n tenant-a get jobs,workloads.kueue.x-k8s.io,pods
kubectl describe clusterqueue tenant-a-cq
kubectl -n tenant-a describe workloads.kueue.x-k8s.io
```{{exec}}

`lab check 3`{{exec}}
