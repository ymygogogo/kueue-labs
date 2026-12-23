## Why is fine-tuning stuck?

After pretraining starts, a four-card fine-tune has no Pod. Locate the blocking layer before increasing quota.

### Establish the baseline

Wait for an active pretraining Pod before submitting the second job to keep ordering deterministic.

`lab remember` · JOB -n NAMESPACE saves metadata.uid locally. A replacement with the same name fails the comparison.

```
kubectl apply -f /opt/kueue-labs/resources/train-six.yaml
kubectl wait -n tenant-a --for=jsonpath='{.status.active}'=1 job/train-six --timeout=90s
kubectl apply -f /opt/kueue-labs/resources/train-a-02.yaml
lab remember train-a-02 -n tenant-a
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
```{{exec}}

Expect suspend=false for train-six and true for train-a-02. Keep the second UID. A suspended Job does not launch new Pods.

### Locate the handoff

Inspect the fine-tune events, its Pods and both Workloads.

```
kubectl describe job train-a-02 -n tenant-a
kubectl get pods -n tenant-a -l batch.kubernetes.io/job-name=train-a-02
kubectl get workloads.kueue.x-k8s.io -n tenant-a
kubectl get workloads.kueue.x-k8s.io -n tenant-a -o json | jq '.items[] |
  {owner:.metadata.ownerReferences[0].name,queue:.spec.queueName,
   conditions:[.status.conditions[]? | {type,status,reason,message}]}'
```{{exec}}

**Expected fields (abridged)**

```text
owner: train-a-02
  type: QuotaReserved
  status: False
  reason: WaitingForQuota
  ... gpu-a100, 2 more needed
```

Expect no Pod. Under owner train-a-02 look for QuotaReserved=False and WaitingForQuota. The scheduler has no Pod to place yet.

### Calculate each shortfall

Read both single-container requests and the queue spec and status. Here headroom is nominalQuota minus reservations.

```
kubectl get jobs -n tenant-a -o json | jq '.items[] |
  {name:.metadata.name,request:.spec.template.spec.containers[0].resources.requests}'
kubectl describe clusterqueue tenant-a-cq
kubectl get clusterqueue tenant-a-cq -o json |
  jq '.status | {pendingWorkloads,admittedWorkloads,flavorsReservation,flavorsUsage}'
kubectl get events -n tenant-a --sort-by=.metadata.creationTimestamp | tail -12
```{{exec}}

|Resource|Limit|Held|Left|New|
|---|---:|---:|---:|---:|
|CPU|128|12|116|8|
|GiB|1024|96|928|64|
|GPU|8|6|2|4|

flavorsReservation counts commitments, flavorsUsage counts admitted requests. Both report six GPUs. Never add them. Events expire, so check current conditions.

### Optional · audit across queues

Skip after the manual calculation. jq expands pools and Flavors, selects matching GPU rows with gpu and subtracts reservations from quota.

```
kubectl get clusterqueues.kueue.x-k8s.io -o json | jq -r '
  def gpu($rows;$flavor):
    first($rows[]? | select(.name==$flavor) | .resources[]?
      | select(.name=="nvidia.com/gpu")) // {};
  (["CQ","FLAVOR","QUOTA","RESERVED","USED","FREE","BR","BU"],
   (.items[] as $q | $q.spec.resourceGroups[].flavors[] as $f |
    $f.resources[] | select(.name=="nvidia.com/gpu") |
    (.nominalQuota|tonumber) as $n |
    gpu($q.status.flavorsReservation;$f.name) as $r |
    gpu($q.status.flavorsUsage;$f.name) as $u |
    [$q.metadata.name,$f.name,$n,$r.total,$u.total,
     (if $r.total!=null then $n-($r.total|tonumber) else "N/A" end),
     $r.borrowed,$u.borrowed] | map(. // "N/A"))) | @tsv'
```{{exec}}

Expect QUOTA / RESERVED / USED / FREE of 8 / 6 / 6 / 2. BR and BU are borrowed portions already included in each ledger. N/A means unreported.

**Expected result**

> Pretraining holds six, fine-tuning waits and two remain.

The single-Pod request must fit in full. Waiting does not consume the last two cards.

**Troubleshooting**

If there is no owned Workload, inspect queue-name, the LocalQueue and controller.

**Optional shortcut** · Use `lab quota` to group both ledgers by queue and Flavor. FREE uses reservations.
