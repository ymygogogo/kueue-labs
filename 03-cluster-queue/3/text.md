## Reserve six cards

Submit six. Read RESERVED, USED and FREE after admission.

**Apply the change**

```
kubectl apply -f /opt/kueue-labs/resources/train-six.yaml
```{{exec}}

**Read the request and its owner**

```
kubectl get jobs.batch -A --show-labels
kubectl get workloads.kueue.x-k8s.io -A
kubectl get pods -A -l batch.kubernetes.io/job-name -o wide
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

> RESERVED 6 · USED 6 · FREE 2.

Reservation accounts for commitments. Usage accounts for admitted demand. They agree after this Job starts.

Selected fields

```text
gpu-a100   nvidia.com/gpu
Quota  Reserved  Used  Free
8      6         6     2
```

Find GPU Total = 6 in both status lists. They overlap. Subtract reserved GPUs once to get 8 − 6 = 2.

**Compare with lab · read only**

`lab jobs` · For each tenant Job, GPU sums one Pod template’s container requests. STATE combines Job conditions, suspend, Workload reason and newest owned Pod phase. NODE reads spec.nodeName.

`quota ← CQ status` 

```
lab quota
lab jobs
```{{exec}}

**Verify**

```
lab check 3
```{{exec}}

**Troubleshooting**

Locate train-six in `kubectl describe workloads.kueue.x-k8s.io -n tenant-a` and inspect resourceUsage.

---

View full manifests (optional)

**Job · tenant-a train-six**

`cat /opt/kueue-labs/resources/train-six.yaml`{{exec}}
