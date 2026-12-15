The queue label selects default. Explicit suspension prevents early execution. Expect the Job UID in Workload ownerReferences.

**Troubleshooting**

Check queue label and UID.

**training**

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  namespace: tenant-a
  name: training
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
            requests: {cpu: 200m, memory: 16Mi}
            limits: {cpu: 200m, memory: 32Mi}
```

```
kubectl apply -f /opt/kueue-labs/resources/training.yaml
kubectl -n tenant-a get job training -o jsonpath="{.metadata.uid}"
kubectl -n tenant-a get workloads.kueue.x-k8s.io -o yaml
```{{exec}}

`lab check 1`{{exec}}
