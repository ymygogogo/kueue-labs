## Reuse the name in B

Reuse default in tenant-b but point spec.clusterQueue to tenant-b-cq.

**Apply the change**

```
kubectl apply -f /opt/kueue-labs/resources/team-b-localqueue.yaml
```{{exec}}

**Inspect with kubectl**

```
kubectl get localqueues.kueue.x-k8s.io -A -o wide
```{{exec}}

**Expected result**

> Both default queues are active with distinct targets.

The Job namespace disambiguates the queue label.

The identity is namespace/name. Follow `spec.clusterQueue` on both entries before comparing usage. The LQ reports usage while the CQ defines nominalQuota.

**Compare with lab · read only**

`lab queues` · Lists LocalQueues and ClusterQueues. Follow namespace/name → spec.clusterQueue. The counters count Workloads, not GPUs.

```
lab queues
```{{exec}}

**Verify**

```
lab check 3
```{{exec}}

**Troubleshooting**

Describe default separately in both namespaces.

---

View full manifests (optional)

**LocalQueue · tenant-b default**

`cat /opt/kueue-labs/resources/team-b-localqueue.yaml`{{exec}}
