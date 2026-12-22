## Raise the quota to sixteen

Change nominalQuota from 8 to 16. Leave both Jobs untouched.

**Apply the change**

```
kubectl apply -f /opt/kueue-labs/resources/team-a-expanded.yaml
```{{exec}}

**Read the request and its owner**

```
kubectl get job train-a-02 -n tenant-a -o custom-columns=UID:.metadata.uid,SUSPEND:.spec.suspend
```{{exec}}

**Inspect with kubectl**

```
kubectl get clusterqueues.kueue.x-k8s.io -o json | jq -c '
  .items[] | .metadata.name as $cq |
  .status | {flavorsReservation,flavorsUsage} | to_entries[] |
  .key as $ledger | .value[]? | .name as $flavor |
  .resources[] | select(.name=="nvidia.com/gpu") |
  [$cq,$flavor,$ledger,.total]'
kubectl get pods -A -l batch.kubernetes.io/job-name -o wide
```{{exec}}

**Expected result**

> Both Running · USED 10 · FREE 6 · same UID.

Kueue rechecks waiting Workloads on the queue update.

Read `spec.cohortName`. These queues have no sharing group. Ten fits within the new 16. This is a quota increase.

**Compare with lab · read only**

`quota ← CQ status` `jobs ← Job UID` `trace ← Job UID` 

```
lab quota
lab jobs
lab trace train-a-02 -n tenant-a
```{{exec}}

**Verify**

```
lab check 6
```{{exec}}

**Troubleshooting**

Check the live ClusterQueue and the second Job UID.

---

View full manifests (optional)

**ClusterQueue ·  tenant-a-cq**

`cat /opt/kueue-labs/resources/team-a-expanded.yaml`{{exec}}
