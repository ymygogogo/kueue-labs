Submit identically named Jobs in separate namespaces. Expect one admission per pool.

**Troubleshooting**

Inspect conditions and flavorsUsage with lab inspect queues.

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

**team-b**

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  namespace: tenant-b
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
kubectl apply -f /opt/kueue-labs/resources/team-b.yaml
kubectl get workloads.kueue.x-k8s.io -A -o wide
```{{exec}}

`lab check 2`{{exec}}
