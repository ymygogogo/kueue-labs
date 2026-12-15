<details name="language">
<summary>简体中文</summary>

改成 H100。原 Pod 通常继续运行。新任务有配额却没有匹配节点，预期已准入且 Pod Pending。

**排查建议**

等待 FailedScheduling 并核对 selector。

</details>

<details name="language" open>
<summary>English</summary>

Relabel H100. Existing Pods normally keep running. Expect the new job to be admitted but Pending because no node matches.

**Troubleshooting**

Wait for FailedScheduling and inspect the selector.

</details>


**probe**

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  namespace: tenant-a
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
worker=$(kubectl get nodes -l '!node-role.kubernetes.io/control-plane' -o name)
kubectl label "$worker" labs.kueue.dev/accelerator=h100 --overwrite
kubectl apply -f /opt/kueue-labs/resources/probe.yaml
kubectl -n tenant-a get workloads.kueue.x-k8s.io,pods
kubectl -n tenant-a describe pods -l job-name=probe
```{{exec}}

`lab check 4`{{exec}}
