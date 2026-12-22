## Compare equal requests

Send four GPUs per team with no product selector. Read the flavor and node for each.

**Apply the change**

```
kubectl apply -f /opt/kueue-labs/resources/train-a-02.yaml
kubectl apply -f /opt/kueue-labs/resources/train-b-01.yaml
```{{exec}}

**Compare the two GPU totals**

```
kubectl get localqueues.kueue.x-k8s.io -A -o json | jq '
  .items[] | {ns:.metadata.namespace,queue:.metadata.name,
    cq:.spec.clusterQueue,usage:.status.flavorsUsage}'
```{{exec}}

**Inspect with kubectl**

```
kubectl get workloads.kueue.x-k8s.io -A -o json | jq '
  .items[] | {name:.metadata.name, queue:.spec.queueName,
    conditions:[.status.conditions[]? | {type,status,reason,message}],
    assignments:.status.admission.podSetAssignments}'
kubectl get jobs.batch -A --show-labels
kubectl get pods -A -l batch.kubernetes.io/job-name -o wide
kubectl get nodes \
  -o custom-columns='NODE:.metadata.name,GPU:.status.allocatable.nvidia\.com/gpu,MODEL:.metadata.labels.nvidia\.com/gpu\.product'
kubectl get clusterqueues.kueue.x-k8s.io -o json | jq -c '
  .items[] | .metadata.name as $cq |
  .status | {flavorsReservation,flavorsUsage} | to_entries[] |
  .key as $ledger | .value[]? | .name as $flavor |
  .resources[] | select(.name=="nvidia.com/gpu") |
  [$cq,$flavor,$ledger,.total]'
```{{exec}}

**Expected result**

> A → A100 · B → H100 · each uses 4/8.

The two routes assign different flavors even though both Jobs use default.

Match nvidia.com/gpu under each LQ’s flavorsUsage. A should show gpu-a100=4 and B gpu-h100=4. Missing status? Check Active and describe the LQ again.

**Compare with lab · read only**

`lab workloads` · Matches Workloads to tenant Jobs by controller UID. ADMITTED comes from Admitted, REASON from QuotaReserved, FLAVOR from the first PodSet assignment.

`lab jobs` · For each tenant Job, GPU sums one Pod template’s container requests. STATE combines Job conditions, suspend, Workload reason and newest owned Pod phase. NODE reads spec.nodeName.

`lab quota` · Per CQ and Flavor, match nvidia.com/gpu by name. QUOTA = nominalQuota. RESERVED and USED are totals from status.flavorsReservation and flavorsUsage. FREE = QUOTA − RESERVED. N/A means unreported.

```
lab workloads
lab jobs
lab quota
```{{exec}}

**Verify**

```
lab check 4
```{{exec}}

**Troubleshooting**

Compare the two ClusterQueue flavor lists.

---

View full manifests (optional)

**Job · tenant-a train-a-02**

`cat /opt/kueue-labs/resources/train-a-02.yaml`{{exec}}

**Job · tenant-b train-b-01**

`cat /opt/kueue-labs/resources/train-b-01.yaml`{{exec}}
