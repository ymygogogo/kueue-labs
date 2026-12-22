## Pin the model

Submit two identical two-GPU requests with different product selectors. Compare flavor and node.

**Apply the change**

```
kubectl apply -f /opt/kueue-labs/resources/train-a100.yaml
kubectl apply -f /opt/kueue-labs/resources/train-h100.yaml
```{{exec}}

**Read the request and its owner**

```
kubectl get jobs -n tenant-a -o json | jq '.items[]|{name:.metadata.name,selector:.spec.template.spec.nodeSelector}'
kubectl get workloads.kueue.x-k8s.io -A -o json | jq '
  .items[] | {name:.metadata.name, queue:.spec.queueName,
    conditions:[.status.conditions[]? | {type,status,reason,message}],
    assignments:.status.admission.podSetAssignments}'
kubectl get pods -A -l batch.kubernetes.io/job-name -o wide
kubectl get nodes \
  -o custom-columns='NODE:.metadata.name,GPU:.status.allocatable.nvidia\.com/gpu,MODEL:.metadata.labels.nvidia\.com/gpu\.product'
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

> A100 and H100 each use two cards.

The Pod selector rules out the other product before quota is reserved.

Compare the original nodeSelector to `status.admission.podSetAssignments[].flavors`, then look up the actual Pod NODE in the product list. Check two GPUs per model.

**Compare with lab · read only**

`lab workloads` · Matches Workloads to tenant Jobs by controller UID. ADMITTED comes from Admitted, REASON from QuotaReserved, FLAVOR from the first PodSet assignment.

`lab jobs` · For each tenant Job, GPU sums one Pod template’s container requests. STATE combines Job conditions, suspend, Workload reason and newest owned Pod phase. NODE reads spec.nodeName.

`quota ← CQ status` 

```
lab workloads
lab jobs
lab quota
```{{exec}}

**Verify**

```
lab check 5
```{{exec}}

**Troubleshooting**

Compare `kubectl get resourceflavor gpu-h100 -o yaml` with the Job selector and Workload assignment.

---

View full manifests (optional)

**Job · tenant-a train-a100**

`cat /opt/kueue-labs/resources/train-a100.yaml`{{exec}}

**Job · tenant-a train-h100**

`cat /opt/kueue-labs/resources/train-h100.yaml`{{exec}}
