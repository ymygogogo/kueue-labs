<details name="language">
<summary>简体中文</summary>

用 LocalQueue 接入队列。首个任务消耗 300m，预期预留量和准入用量相同。

**排查建议**

检查 lab inspect queues 的 Conditions 与 flavorsUsage。

</details>

<details name="language" open>
<summary>English</summary>

Connect via LocalQueue. Expect 300m both reserved and admitted for the first job.

**Troubleshooting**

Inspect conditions and flavorsUsage with lab inspect queues.

</details>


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

**first**

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  namespace: tenant-a
  name: first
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
kubectl apply -f /opt/kueue-labs/resources/lq-a.yaml
kubectl apply -f /opt/kueue-labs/resources/first.yaml
kubectl -n tenant-a get jobs,workloads.kueue.x-k8s.io,pods
kubectl describe clusterqueue tenant-a-cq
```{{exec}}

`lab check 2`{{exec}}
