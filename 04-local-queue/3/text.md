Change the namespace label so it no longer matches tenant-b-cq. The running Job keeps its admission. The new one-card request reports Misconfigured despite spare quota.

**test-b**

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: test-b
  namespace: tenant-b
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
            requests: {cpu: "2", memory: 16Gi, nvidia.com/gpu: "1"}
            limits: {cpu: "2", memory: 16Gi, nvidia.com/gpu: "1"}
```

```
kubectl label ns tenant-b labs.kueue.dev/tenant=blocked --overwrite
kubectl apply -f /opt/kueue-labs/resources/test-b.yaml
kubectl describe workloads -n tenant-b
```{{exec}}

**Expected result**

> test-b → Misconfigured · train-b still Running

**Troubleshooting**

Read the QuotaReserved reason and compare namespaceSelector with kubectl get ns --show-labels.

`lab check 3`{{exec}}
