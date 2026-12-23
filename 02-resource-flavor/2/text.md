## Who selects the model?

Run three two-card jobs. Pin two models and leave the last open.

### Pin two models

Compare nodeSelector and tolerations. A toleration removes a barrier while selectors restrict the model.

```
grep -E 'product|tolerations|kwok.x' /opt/kueue-labs/resources/train-{a100,h100}.yaml
kubectl apply -f /opt/kueue-labs/resources/train-a100.yaml
kubectl apply -f /opt/kueue-labs/resources/train-h100.yaml
kubectl wait -n tenant-a --for=jsonpath='{.status.active}'=1 job/train-a100 --timeout=90s
kubectl wait -n tenant-a --for=jsonpath='{.status.active}'=1 job/train-h100 --timeout=90s
kubectl get workloads.kueue.x-k8s.io -n tenant-a -o json | jq '.items[] |
  {job:.metadata.ownerReferences[0].name,cq:.status.admission.clusterQueue,
   assignment:.status.admission.podSetAssignments[]?}'
```{{exec}}

Find the GPU key under assignment.flavors by job. Each resourceUsage records two.

### Leave the model open

Confirm the third manifest selects only virtual nodes. Compare the stored selector after submission.

```
grep -A3 nodeSelector /opt/kueue-labs/resources/train-auto.yaml
kubectl apply -f /opt/kueue-labs/resources/train-auto.yaml
kubectl wait -n tenant-a --for=jsonpath='{.status.active}'=1 job/train-auto --timeout=90s
kubectl get job train-auto -n tenant-a -o json | jq .spec.template.spec.nodeSelector
kubectl get workloads.kueue.x-k8s.io -n tenant-a -o json | jq '.items[] |
  {job:.metadata.ownerReferences[0].name,cq:.status.admission.clusterQueue,
   assignment:.status.admission.podSetAssignments[]?}'
```{{exec}}

**Expected fields (abridged)**

```text
train-auto
  nvidia.com/gpu: gpu-a100
  nvidia.com/gpu.product: NVIDIA-A100
```

train-auto receives gpu-a100. The stored Job now selects NVIDIA-A100.

### Verify placement and usage

Match each Pod NODE to its model, then inspect both totals.

```
kubectl get pods -n tenant-a -o wide
kubectl get nodes -L nvidia.com/gpu.product
kubectl get clusterqueue tenant-a-cq -o json |
  jq '.status | {pendingWorkloads,admittedWorkloads,flavorsReservation,flavorsUsage}'
```{{exec}}

Two A100 jobs consume two each. One H100 job consumes two.

**Expected result**

> Four A100s and two H100s are accounted.

Both fit here. The flexible request takes the first fitting Flavor in this configuration.

**Troubleshooting**

Compare manifest, assignment and node labels if models differ.
