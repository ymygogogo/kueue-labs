## Will a second Pod appear?

Predict whether a second four-GPU request raises reservations. Record its UID and match train-a-02 in Owner References.

**Apply the change**

`lab remember` · JOB -n NAMESPACE saves metadata.uid locally. A replacement with the same name fails the comparison.

```
kubectl apply -f /opt/kueue-labs/resources/train-a-02.yaml
lab remember train-a-02 -n tenant-a
```{{exec}}

**Inspect with kubectl**

```
kubectl get job train-a-02 -n tenant-a -o custom-columns=UID:.metadata.uid,SUSPEND:.spec.suspend
kubectl describe workloads.kueue.x-k8s.io -n tenant-a
kubectl get pods -n tenant-a -l batch.kubernetes.io/job-name=train-a-02 -o wide
```{{exec}}

**Expected result**

> suspended=true · WaitingForQuota · pod=- · A still uses 8/8.

There is no Pod to schedule yet. Kueue keeps the Job suspended because four exceeds the remaining zero.

Selected fields

```text
Type: QuotaReserved
Status: False
Reason: WaitingForQuota
```

Follow the Job UID to its Workload. `QuotaReserved=False` explains the wait. No owned Pod means no scheduling attempt. Check the CQ still reserves 8, not 12.

**Compare with lab · read only**

`lab trace` · JOB -n NAMESPACE selects a Job. Its UID links the Workload and newest owned Pod. Read suspend, QuotaReserved reason, Admitted, assigned Flavor and nodeName. A dash means no value. Queue totals follow.

```
lab trace train-a-02 -n tenant-a
```{{exec}}

**Verify**

```
lab check 3
```{{exec}}

**Troubleshooting**

Inspect QuotaReserved with kubectl describe workloads -n tenant-a.

---

View full manifests (optional)

**Job · tenant-a train-a-02**

`cat /opt/kueue-labs/resources/train-a-02.yaml`{{exec}}
