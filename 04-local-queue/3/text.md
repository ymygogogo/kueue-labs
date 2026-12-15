Relabel B before submitting probe. Its 300m remaining budget suffices but the namespace fails selection. Expect suspension.

**Troubleshooting**

Check kubectl get ns --show-labels.

**probe-b**

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  namespace: tenant-b
  name: probe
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
kubectl label ns tenant-b labs.kueue.dev/tenant=blocked --overwrite
kubectl apply -f /opt/kueue-labs/resources/probe-b.yaml
kubectl -n tenant-b describe workloads.kueue.x-k8s.io
```{{exec}}

`lab check 3`{{exec}}
