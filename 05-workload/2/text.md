## Occupy eight cards

Keep a pretraining run alive while a researcher submits a smaller experiment.

**Apply the change**

```
kubectl apply -f /opt/kueue-labs/resources/train-a-01.yaml
```{{exec}}

**Inspect with kubectl**

```
kubectl get jobs.batch -A --show-labels
kubectl get workloads.kueue.x-k8s.io -A
kubectl get pods -A -l batch.kubernetes.io/job-name -o wide
kubectl get clusterqueues.kueue.x-k8s.io -o json | jq -c '
  .items[] | .metadata.name as $cq |
  .status | {flavorsReservation,flavorsUsage} | to_entries[] |
  .key as $ledger | .value[]? | .name as $flavor |
  .resources[] | select(.name=="nvidia.com/gpu") |
  [$cq,$flavor,$ledger,.total]'
```{{exec}}

**Expected result**

> USED reaches 8 and FREE reaches 0.

KWOK keeps the simulated Pod running until you signal completion.

**Compare with lab · read only**

`lab jobs` · For each tenant Job, GPU sums one Pod template’s container requests. STATE combines Job conditions, suspend, Workload reason and newest owned Pod phase. NODE reads spec.nodeName.

`quota ← CQ status` 

```
lab quota
lab jobs
```{{exec}}

**Verify**

```
lab check 2
```{{exec}}

**Troubleshooting**

Run `kubectl describe job train-a-01 -n tenant-a` and inspect its events and suspend flag.

---

View full manifests (optional)

**Job · tenant-a train-a-01**

`cat /opt/kueue-labs/resources/train-a-01.yaml`{{exec}}
