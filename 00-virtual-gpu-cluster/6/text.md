## Did the original Job resume?

Compare the UID with your earlier note. Wait for the check before reading both budgets.

**Read the request and its owner**

```
kubectl get job train-a-02 -n tenant-a -o custom-columns=UID:.metadata.uid,SUSPEND:.spec.suspend
kubectl get pods -n tenant-a -o wide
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

> Same UID · suspended=false · both teams use 4/8.

The original Job resumed without resubmission. A’s usage moved directly from eight to four as observed after reconciliation.

A can go straight from 8 to 4 between observations. Compare the UID saved at submission. Only the final step requires zero.

**Compare with lab · read only**

`trace ← Job UID` `jobs ← Job UID` 

```
lab trace train-a-02 -n tenant-a
lab jobs
```{{exec}}

**Verify**

```
lab check 6
```{{exec}}

**Troubleshooting**

Compare the old Job UID and current Workload owner. Do not recreate the Job.
