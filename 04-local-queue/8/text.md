## Repair B without resubmitting

Restore B’s label and compare the waiting UID and both teams’ counters.

**Apply the change**

```
kubectl label ns tenant-b labs.kueue.dev/tenant=tenant-b --overwrite
```{{exec}}

**Inspect with kubectl**

```
kubectl get localqueues.kueue.x-k8s.io -A -o json | jq '
  .items[] | {ns:.metadata.namespace,queue:.metadata.name,
    cq:.spec.clusterQueue,usage:.status.flavorsUsage}'
kubectl get clusterqueues.kueue.x-k8s.io -o json | jq -c '
  .items[] | .metadata.name as $cq |
  .status | {flavorsReservation,flavorsUsage} | to_entries[] |
  .key as $ledger | .value[]? | .name as $flavor |
  .resources[] | select(.name=="nvidia.com/gpu") |
  [$cq,$flavor,$ledger,.total]'
kubectl get jobs.batch -A --show-labels
kubectl get workloads.kueue.x-k8s.io -A
kubectl get pods -A -l batch.kubernetes.io/job-name -o wide
```{{exec}}

**Expected result**

> The original Job runs on H100. B uses 5/8 and A stays at 4/8.

Kueue can admit the waiting request once the namespace matches again.

Compare the saved UID and the two LQ totals. B moves from 4 to 5. Check the original B Pod also kept running.

**Compare with lab · read only**

`trace ← Job UID` `jobs ← Job UID` 

```
lab trace train-b-02 -n tenant-b
lab jobs
```{{exec}}

**Verify**

```
lab check 8
```{{exec}}

**Troubleshooting**

Check both UID and the live label.
