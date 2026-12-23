## Trace recovery and placement

No resubmission is allowed. Track the UID, conditions and node across recovery.

### Release quota and follow recovery

Note the four-card UID. Simulate only the eight-card exit and wait for an active fine-tuning Pod.

`lab job complete` · JOB -n NAMESPACE checks ownership, running state, virtual node and resourceVersion before labeling existing simulated Pods action=complete. KWOK reports success.

```
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
lab job complete train-a-01 -n tenant-a
kubectl wait -n tenant-a --for=condition=Complete job/train-a-01 --timeout=90s
kubectl wait -n tenant-a --for=jsonpath='{.status.active}'=1 job/train-a-02 --timeout=90s
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
```{{exec}}

train-a-01 completes. The same train-a-02 UID changes from suspended to resumed.

### Inspect admission

Read assigned Flavor and resourceUsage, then inspect the resumed template.

```
kubectl get workloads.kueue.x-k8s.io -n tenant-a -o json | jq '.items[] |
  {job:.metadata.ownerReferences[0].name,cq:.status.admission.clusterQueue,
   assignment:.status.admission.podSetAssignments[]?}'
kubectl get job train-a-02 -n tenant-a -o json | jq .spec.template.spec.nodeSelector
```{{exec}}

gpu-a100 assigns four cards. The Job now selects NVIDIA-A100. Selectors describe eligible nodes only.

### Confirm placement

Select Pods by controller UID and match nodeName to the node model.

```
kubectl get pods -n tenant-a -l "batch.kubernetes.io/controller-uid=$(kubectl get job train-a-02 -n tenant-a -o jsonpath='{.metadata.uid}')" -o wide
kubectl get nodes -L nvidia.com/gpu.product
kubectl get events -n tenant-a --sort-by=.metadata.creationTimestamp | tail -12
```{{exec}}

**Expected fields (abridged)**

```text
NAME                  STATUS   NODE
train-a-02-<suffix>   Running  gpu-a100-<id>
```

NODE should identify an A100 and the Pod should be Running. On real nodes also inspect container readiness and application logs.

**Expected result**

> The original four-card job is admitted and bound to A100.

Reservation, admission, resumption, Pod creation and binding are separate transitions and may converge quickly.

**Troubleshooting**

For admitted but unbound Pods use kubectl describe pods -n tenant-a.

**Optional shortcut** · `lab trace train-a-02 -n tenant-a` groups conditions and latest Pod by UID. Inspect all replicas individually.
