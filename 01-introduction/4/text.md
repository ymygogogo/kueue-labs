## Build a minimal path

Create two namespaces but give only A a default LocalQueue. Route it to an eight-GPU A100 queue.

**Apply the change**

```
kubectl apply -f /opt/kueue-labs/resources/tenant-a.yaml
kubectl apply -f /opt/kueue-labs/resources/tenant-b.yaml
kubectl apply -f /opt/kueue-labs/resources/gpu-a100.yaml
kubectl apply -f /opt/kueue-labs/resources/team-a-clusterqueue.yaml
kubectl apply -f /opt/kueue-labs/resources/team-a-localqueue.yaml
```{{exec}}

**Find the queue in this namespace**

```
kubectl get localqueues.kueue.x-k8s.io -A -o wide
```{{exec}}

**Inspect with kubectl**

```
kubectl describe clusterqueue.kueue.x-k8s.io tenant-a-cq
```{{exec}}

**Expected result**

> Only tenant-a/default exists. Its ClusterQueue is active.

The namespace selector gates access to the ClusterQueue. B has no default entry point.

**Compare with lab · read only**

`lab queues` · Lists LocalQueues and ClusterQueues. Follow namespace/name → spec.clusterQueue. The counters count Workloads, not GPUs.

`lab quota` · Per CQ and Flavor, match nvidia.com/gpu by name. QUOTA = nominalQuota. RESERVED and USED are totals from status.flavorsReservation and flavorsUsage. FREE = QUOTA − RESERVED. N/A means unreported.

```
lab queues
lab quota
```{{exec}}

**Verify**

```
lab check 4
```{{exec}}

**Troubleshooting**

Inspect kubectl describe localqueue default -n tenant-a.

---

View full manifests (optional)

**Namespace ·  tenant-a**

`cat /opt/kueue-labs/resources/tenant-a.yaml`{{exec}}

**Namespace ·  tenant-b**

`cat /opt/kueue-labs/resources/tenant-b.yaml`{{exec}}

**ResourceFlavor ·  gpu-a100**

`cat /opt/kueue-labs/resources/gpu-a100.yaml`{{exec}}

**ClusterQueue ·  tenant-a-cq**

`cat /opt/kueue-labs/resources/team-a-clusterqueue.yaml`{{exec}}

**LocalQueue · tenant-a default**

`cat /opt/kueue-labs/resources/team-a-localqueue.yaml`{{exec}}
