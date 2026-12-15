<details name="language">
<summary>简体中文</summary>

剩余 200m，小于 300m。预期第二个 Job 保持 suspend，不能只根据没有 Pod 判断原因。

**排查建议**

检查 lab inspect queues 的 Conditions 与 flavorsUsage。

</details>

<details name="language" open>
<summary>English</summary>

200m remains, below 300m. Expect a suspended second Job. Missing Pods alone cannot explain why.

**Troubleshooting**

Inspect conditions and flavorsUsage with lab inspect queues.

</details>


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
