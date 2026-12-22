## Use all of A’s budget

A starts pretraining. Will this consume the entire cluster or just A’s budget?

Read `train-a-01.yaml` before applying. The Job label `kueue.x-k8s.io/queue-name: default` selects this namespace’s LQ. The author sets `spec.suspend: true` to prevent early Pod creation. Kueue resumes the Job after admission.

`spec.template.metadata.labels` goes onto the Pod. `simulation=gpu-job` marks a simulated task. `action=hold` keeps it outside the completion rule even after it starts. The selector limits placement to virtual nodes. Tolerating the fake taint only removes that exclusion.

```yaml
requests: {cpu: "16", memory: 128Gi, nvidia.com/gpu: "8"}
```

**Apply the change**

```
kubectl apply -f /opt/kueue-labs/resources/train-a-01.yaml
```{{exec}}

**Read the request and its owner**

```
kubectl get job train-a-01 -n tenant-a -o json |
  jq '{suspend:.spec.suspend,requests:.spec.template.spec.containers[].resources.requests}'
kubectl get workloads.kueue.x-k8s.io -A
kubectl get pods -n tenant-a -o wide
```{{exec}}

**Compare the two GPU totals**

```
kubectl describe localqueue.kueue.x-k8s.io default -n tenant-a
kubectl describe clusterqueue.kueue.x-k8s.io tenant-a-cq
```{{exec}}

**Inspect with kubectl**

Find the actual node via the Pod’s Job label and read Allocated resources. If the Pod is still unbound, repeat this query after verification.

```
node=$(kubectl get pods -n tenant-a -l batch.kubernetes.io/job-name=train-a-01 \
  -o jsonpath='{.items[*].spec.nodeName}')
if [[ -n $node ]]; then
  kubectl describe node "$node" | sed -n '/Allocated resources:/,/Events:/p'
fi
```{{exec}}

**Expected result**

> train-a-01 Running · A 8/8 · B 0/8 · 56 GPUs free.

A Pod bound to one A100 node. The other three A100 nodes still offer 24 GPUs.

Selected fields

```text
Admitted Workloads: 1
gpu-a100 / nvidia.com/gpu
  Nominal Quota: 8
  Reservation Total: 8
  Usage Total: 8
```

`Admitted Workloads = 1` counts one request. This Job needs one Pod × 8 GPUs. In both LQ and CQ find GPU Total = 8. The same eight cards appear in reservation and usage. Never add them. The actual NODE can vary. The last query reads Allocated resources from the bound node. Requests cannot tell you how busy the GPU is.

**Compare with lab · read only**

`lab jobs` · For each tenant Job, GPU sums one Pod template’s container requests. STATE combines Job conditions, suspend, Workload reason and newest owned Pod phase. NODE reads spec.nodeName.

`quota ← CQ status` `gpu ← Node + Pod requests` 

```
lab jobs
lab quota
lab gpu
```{{exec}}

**Verify**

```
lab check 2
```{{exec}}

**Troubleshooting**

Check NODE in `kubectl get pods -n tenant-a -o wide`. If empty, read PodScheduled and events.

---

View full manifests (optional)

**Job · tenant-a train-a-01**

`cat /opt/kueue-labs/resources/train-a-01.yaml`{{exec}}
