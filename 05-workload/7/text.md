## Verify admission

Compare the original UID and check both conditions. These transitions can happen too fast to see separately.

**Read the request and its owner**

```
uid=$(kubectl get job train-a-02 -n tenant-a -o jsonpath='{.metadata.uid}')
echo "$uid"
kubectl get workloads.kueue.x-k8s.io -n tenant-a -o json |
  jq --arg uid "$uid" '
    .items[] | select(any(.metadata.ownerReferences[]?;
      .controller and .kind=="Job" and .uid==$uid)) |
    {name:.metadata.name,queue:.spec.queueName,
     sets:[.spec.podSets[]|{name,count,
       requests:.template.spec.containers[].resources.requests}],
     conditions:[.status.conditions[]? | {type,status,reason}],
     admission:.status.admission}'
kubectl get pods -n tenant-a -l "batch.kubernetes.io/controller-uid=$uid" -o wide
```{{exec}}

**Inspect with kubectl**

```
kubectl get clusterqueues.kueue.x-k8s.io -o json | jq -c '
  .items[] | .metadata.name as $cq |
  .status | {flavorsReservation,flavorsUsage} | to_entries[] |
  .key as $ledger | .value[]? | .name as $flavor |
  .resources[] | select(.name=="nvidia.com/gpu") |
  [$cq,$flavor,$ledger,.total]'
```{{exec}}

**Expected result**

> Same UID, reserved=True, admitted=True, USED=4.

Without extra admission checks a reservation can lead directly to admission.

Selected fields

```text
QuotaReserved  True
Admitted       True
clusterQueue   tenant-a-cq
```

If QuotaReserved=True but Admitted is not True, inspect status.admissionChecks and topology requirements before investigating node events.

**Compare with lab · read only**

`trace ← Job UID` `quota ← CQ status` 

```
lab trace train-a-02 -n tenant-a
lab quota
```{{exec}}

**Verify**

```
lab check 7
```{{exec}}

**Troubleshooting**

Check the first Workload has finished.
