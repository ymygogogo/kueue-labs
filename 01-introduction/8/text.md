Another engineer needs four GPUs. The first Job holds all eight allowed to this team. Predict whether a Pod will appear. Record the UID of four so you can identify it later.

**four**

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: four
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
            requests: {cpu: "8", memory: 64Gi, nvidia.com/gpu: "4"}
            limits: {cpu: "8", memory: 64Gi, nvidia.com/gpu: "4"}
```

```
kubectl apply -f /opt/kueue-labs/resources/four.yaml
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPENDED:.spec.suspend
kubectl describe workloads -n tenant-a
kubectl get pods -n tenant-a
lab gpu
```{{exec}}

**Expected result**

> four → suspend=true · WaitingForQuota · no Pod. Team usage stays at 8/8.

**Troubleshooting**

If four starts immediately, verify that train is Running and nominalQuota is 8.

`lab check 8`{{exec}}
