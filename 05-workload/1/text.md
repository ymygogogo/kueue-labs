<details name="language">
<summary>简体中文</summary>

队列标签选择 default。显式 suspend 避免提前运行。预期 Workload 的 ownerReferences UID 等于 Job UID。

**排查建议**

核对队列标签和 UID。

</details>

<details name="language" open>
<summary>English</summary>

The queue label selects default. Explicit suspension prevents early execution. Expect the Job UID in Workload ownerReferences.

**Troubleshooting**

Check queue label and UID.

</details>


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
