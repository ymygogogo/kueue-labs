## Identify both requests

Pretraining needs eight cards, fine-tuning four. Identify both requests using Job UIDs.

### Read the submission route

Inspect the route, budget and empty pool before reading the Job below.

```
kubectl get localqueues -A
kubectl get clusterqueues
kubectl describe clusterqueue tenant-a-cq
```{{exec}}

queue-name targets default. suspend controls execution. This simple Job omits parallelism and completions, both defaulting to one. Requests are per Pod.

### Start eight-card pretraining

Fill A with train-a-01. active=1 means an active Pod exists. Check binding separately.

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: train-a-01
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
            requests: {cpu: "16", memory: 128Gi, nvidia.com/gpu: "8"}
            limits: {cpu: "16", memory: 128Gi, nvidia.com/gpu: "8"}
```

```
kubectl apply -f /opt/kueue-labs/resources/train-a-01.yaml
kubectl wait -n tenant-a --for=jsonpath='{.status.active}'=1 job/train-a-01 --timeout=90s
kubectl get workloads.kueue.x-k8s.io -n tenant-a
kubectl get pods -n tenant-a -o wide
kubectl get clusterqueue tenant-a-cq -o json |
  jq '.status | {pendingWorkloads,admittedWorkloads,flavorsReservation,flavorsUsage}'
```{{exec}}

Find admission, a Pod NODE and total=8 on gpu-a100. A new Pod may still lack a NODE. Repeat the Pod query.

### Submit a four-card fine-tune

Use tenant-a/default again. Read UID and suspension, then look for a Pod.

`lab remember` · JOB -n NAMESPACE saves metadata.uid locally. A replacement with the same name fails the comparison.

```
kubectl apply -f /opt/kueue-labs/resources/train-a-02.yaml
lab remember train-a-02 -n tenant-a
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
kubectl get pods -n tenant-a -l batch.kubernetes.io/job-name=train-a-02
```{{exec}}

train-a-02 stays suspended with no Pod. The two Jobs have distinct UIDs even though the queue name matches.

### Follow ownership by UID

Note the Job UID. In the same namespace find Workload ownerReferences with kind=Job, controller=true and matching UID.

```
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
kubectl get workloads.kueue.x-k8s.io -n tenant-a -o json | jq '.items[] |
  {name:.metadata.name,owner:.metadata.ownerReferences,queue:.spec.queueName}'
```{{exec}}

**Expected fields (abridged)**

```text
kind: Job
name: train-a-02
uid: <uid-2>
controller: true
```

Both Workloads use default. Recreating a Job changes its UID. Matching on name alone can pick an old object.

**Expected result**

> Two Jobs own one Workload each. Only pretraining has an active Pod.

Both resources link to the Job. Similar names and timestamps cannot prove ownership.

**Troubleshooting**

Check namespace and recreation on UID mismatch.
