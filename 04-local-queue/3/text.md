## Repair a tenant label with spare quota

Simulate a bad edit. B’s existing job runs but a one-card request stalls. Keep all jobs and limits intact.

### Inject one bad edit

In the sandbox only, change tenant-b’s tenant label to blocked. Submit one card and record identity.

`lab remember` · JOB -n NAMESPACE saves metadata.uid locally. A replacement with the same name fails the comparison.

`lab capture` · Wait for the named state and save local evidence tied to this queue and Job. Stop on timeout. No cluster writes.

```
kubectl label ns tenant-b labs.kueue.dev/tenant=blocked --overwrite
kubectl apply -f /opt/kueue-labs/resources/train-b-02.yaml
lab remember train-b-02 -n tenant-b
lab capture blocked
kubectl get jobs -n tenant-b -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
```{{exec}}

Note train-b-02’s UID. Only the new Job is suspended. The old one continues.

### Check budget, then eligibility

Inspect waiting reason, queue selector, actual labels and Pods.

```
kubectl get workloads.kueue.x-k8s.io -n tenant-b -o json | jq '.items[] |
  {owner:.metadata.ownerReferences[0].name,queue:.spec.queueName,
   conditions:[.status.conditions[]? | {type,status,reason,message}]}'
kubectl describe clusterqueue tenant-b-cq
kubectl get ns tenant-b --show-labels
kubectl get pods -n tenant-b -o wide
```{{exec}}

**Expected fields (abridged)**

```text
owner: train-b-02
  QuotaReserved: False
  reason: Misconfigured
  labs.kueue.dev/tenant=blocked
```

QuotaReserved=False with Misconfigured. Four of eight remain, enough for one. The selector requires tenant-b but finds blocked.

### Restore only the label

Do not reapply the Job. Compare UID, Pods and usage after repair.

```
kubectl label ns tenant-b labs.kueue.dev/tenant=tenant-b --overwrite
kubectl wait -n tenant-b --for=jsonpath='{.status.active}'=1 job/train-b-02 --timeout=90s
kubectl get jobs -n tenant-b -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
kubectl get pods -A -l batch.kubernetes.io/job-name -o wide
kubectl get clusterqueues -o json | jq '.items[] | [.metadata.name,.status.flavorsUsage]'
```{{exec}}

The original UID has suspend=false. B’s new Pod lands on H100 while A keeps running.

**Expected result**

> The original request resumes. B uses five H100s while A keeps four A100s.

Restoring eligibility triggers reconsideration. More quota would not repair a label mismatch.

**Troubleshooting**

Match conditions by owner UID and confirm you repaired the namespace label.
