## Deliver an eight-A100 pool

How can A use eight A100s out of 64 cards? Hand over an empty queue.

### Count the available models

Count training nodes by model. Read allocatable on each one.

```
kubectl get nodes -L nvidia.com/gpu.product
kubectl get nodes -o custom-columns='NODE:.metadata.name,GPU:.status.allocatable.nvidia\.com/gpu'
```{{exec}}

Four A100 and four H100 nodes advertise eight each. Capacity is the node total. Allocatable is the scheduling ceiling before subtracting bound requests. Both real nodes lack GPU entries.

### Identify eligible nodes

Inspect the preinstalled Flavor and tenant label.

```
kubectl get resourceflavor gpu-a100 -o yaml
kubectl get ns tenant-a --show-labels
```{{exec}}

nodeLabels selects NVIDIA-A100. nodeTaints describes a NoSchedule taint that jobs must tolerate. The namespace tenant label should read tenant-a.

### Set three quotas

namespaceSelector restricts eligible namespaces. coveredResources lists the resources accounted together. Each nominalQuota applies independently. Read before applying.

```yaml
apiVersion: kueue.x-k8s.io/v1beta2
kind: ClusterQueue
metadata:
  name: tenant-a-cq
spec:
  namespaceSelector:
    matchLabels:
      labs.kueue.dev/tenant: tenant-a
  resourceGroups:
    - coveredResources: [cpu, memory, nvidia.com/gpu]
      flavors:
        - name: gpu-a100
          resources:
            - name: cpu
              nominalQuota: "128"
            - name: memory
              nominalQuota: 1Ti
            - name: nvidia.com/gpu
              nominalQuota: "8"
```

```
kubectl apply -f /opt/kueue-labs/resources/team-a-clusterqueue.yaml
kubectl wait --for=condition=Active clusterqueue/tenant-a-cq --timeout=60s
kubectl describe clusterqueue tenant-a-cq
```{{exec}}

**Expected fields (abridged)**

```text
Type: Active
Status: True
gpu-a100 / nvidia.com/gpu
  nominalQuota: 8
  reserved: 0   used: 0
```

Spec sets 128 CPUs, 1 TiB and eight GPUs. In controller-written Status look for Active=True and both gpu-a100 totals at zero. Wait for missing rows.

### Connect the submission queue

Create default in tenant-a. Its spec.clusterQueue points to a cluster-wide budget.

```yaml
apiVersion: kueue.x-k8s.io/v1beta2
kind: LocalQueue
metadata:
  name: default
  namespace: tenant-a
spec:
  clusterQueue: tenant-a-cq
```

```
kubectl apply -f /opt/kueue-labs/resources/team-a-localqueue.yaml
kubectl wait -n tenant-a --for=condition=Active localqueue/default --timeout=60s
kubectl describe localqueue default -n tenant-a
```{{exec}}

Find Cluster Queue = tenant-a-cq and Active=True. Multiple routes into one pool share its quota.

**Expected result**

> Active route, eight A100s, zero reserved and used.

Without a Cohort there is no borrowing. The cap limits concurrent requests while nodes can still be shared.

**Troubleshooting**

If inactive, check the Flavor name and describe Conditions.
