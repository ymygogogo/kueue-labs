## Give each model a budget

List A100 first and H100 second. Give each 16 GPUs and connect the default queue.

**Apply the change**

```
kubectl apply -f /opt/kueue-labs/resources/team-a-dual.yaml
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

> Two rows, each with QUOTA 16 and USED 0.

Each flavor has its own resource counters within this ClusterQueue.

**Compare with lab · read only**

`lab quota` · Per CQ and Flavor, match nvidia.com/gpu by name. QUOTA = nominalQuota. RESERVED and USED are totals from status.flavorsReservation and flavorsUsage. FREE = QUOTA − RESERVED. N/A means unreported.

`lab queues` · Lists LocalQueues and ClusterQueues. Follow namespace/name → spec.clusterQueue. The counters count Workloads, not GPUs.

```
lab quota
lab queues
```{{exec}}

**Verify**

```
lab check 4
```{{exec}}

**Troubleshooting**

Inspect Active on tenant-a-cq.

---

View full manifests (optional)

**ClusterQueue ·  tenant-a-cq**

`cat /opt/kueue-labs/resources/team-a-dual.yaml`{{exec}}

**LocalQueue · tenant-a default**

`cat /opt/kueue-labs/resources/team-a-localqueue.yaml`{{exec}}
