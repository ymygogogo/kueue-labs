## Restore the original budget

Usage is now below eight. Restore the original manifest and check the surviving Job.

**Try it yourself** · **Hypothetical sharing only.** Suppose an eight-card queue can borrow four. Four more are reserved pending approval. How can reservation be 12 and usage still 8?

**Apply the change**

```
kubectl apply -f /opt/kueue-labs/resources/team-a-clusterqueue.yaml
```{{exec}}

**Inspect with kubectl**

```
kubectl describe clusterqueue.kueue.x-k8s.io tenant-a-cq
kubectl get job train-a-02 -n tenant-a -o custom-columns=UID:.metadata.uid,SUSPEND:.spec.suspend
```{{exec}}

**Expected result**

> QUOTA 8 · USED 4 · FREE 4.

The running request fits both budgets. This test covers a reduction above current usage.

Stable GPU totals for steps 3–8 are `6 → 6 → 6 → 10 → 4 → 4` for both reservation and usage.

**Compare with lab · read only**

`quota ← CQ status` `jobs ← Job UID` 

```
lab quota
lab jobs
```{{exec}}

**Verify**

```
lab check 8
```{{exec}}

**Troubleshooting**

Verify train-six completed before reducing the quota.

---

View full manifests (optional)

**ClusterQueue ·  tenant-a-cq**

`cat /opt/kueue-labs/resources/team-a-clusterqueue.yaml`{{exec}}
