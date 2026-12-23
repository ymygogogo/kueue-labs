## Budget 16 cards per model

Both models advertise nvidia.com/gpu. How can accounting distinguish them?

### Count the available models

Count training nodes by model. Read allocatable on each one.

```
kubectl get nodes -L nvidia.com/gpu.product
kubectl get nodes -o custom-columns='NODE:.metadata.name,GPU:.status.allocatable.nvidia\.com/gpu'
```{{exec}}

Four A100 and four H100 nodes advertise eight each. Capacity is the node total. Allocatable is the scheduling ceiling before subtracting bound requests. Both real nodes lack GPU entries.

### Describe models and taints

Inspect actual labels and taints. nodeLabels controls matching. nodeTaints tells Kueue which tolerations to check.

```yaml
apiVersion: kueue.x-k8s.io/v1beta2
kind: ResourceFlavor
metadata:
  name: gpu-a100
spec:
  nodeLabels:
    labs.kueue.dev/node-type: virtual-gpu
    nvidia.com/gpu.product: NVIDIA-A100
  nodeTaints:
    - key: kwok.x-k8s.io/node
      value: fake
      effect: NoSchedule
```

```yaml
apiVersion: kueue.x-k8s.io/v1beta2
kind: ResourceFlavor
metadata:
  name: gpu-h100
spec:
  nodeLabels:
    labs.kueue.dev/node-type: virtual-gpu
    nvidia.com/gpu.product: NVIDIA-H100
  nodeTaints:
    - key: kwok.x-k8s.io/node
      value: fake
      effect: NoSchedule
```

```
kubectl get node gpu-a100-01 -o json | jq '{labels:.metadata.labels,taints:.spec.taints}'
kubectl apply -f /opt/kueue-labs/resources/gpu-a100.yaml
kubectl apply -f /opt/kueue-labs/resources/gpu-h100.yaml
kubectl get resourceflavors
```{{exec}}

The two objects select different models. NoSchedule blocks new Pods without tolerations. Jobs supply tolerations here. Flavors do not label nodes.

### Account by model

Read Flavor order and each nominalQuota before creating the pool.

```
cat /opt/kueue-labs/resources/team-a-dual.yaml
kubectl apply -f /opt/kueue-labs/resources/team-a-dual.yaml
kubectl wait --for=condition=Active clusterqueue/tenant-a-cq --timeout=60s
```{{exec}}

**Expected fields (abridged)**

```text
gpu-a100  nvidia.com/gpu  16
gpu-h100  nvidia.com/gpu  16
```

gpu-a100 precedes gpu-h100. Two 16-card budgets cannot provision one 32-card Pod.

### Connect the submission queue

Create default in tenant-a. Its spec.clusterQueue points to a cluster-wide budget.

```
kubectl apply -f /opt/kueue-labs/resources/team-a-localqueue.yaml
kubectl wait -n tenant-a --for=condition=Active localqueue/default --timeout=60s
kubectl describe localqueue default -n tenant-a
```{{exec}}

Find Cluster Queue = tenant-a-cq and Active=True. Multiple routes into one pool share its quota.

**Expected result**

> One route serves two Flavors with 16 cards each.

Flavors describe resource attributes. The ClusterQueue allocates quota to each.

**Troubleshooting**

On Active=False check for missing or misspelled Flavors.
