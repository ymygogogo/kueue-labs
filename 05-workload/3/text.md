## Submit the experiment

Will Kubernetes create a Pod immediately? Save the Job UID locally for comparison.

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

> suspended=true, WaitingForQuota, pod=-.

A suspended Job creates no new Pods. The scheduler has nothing to place.

Look for the Job label, Workload queue name and QuotaReserved reason. An empty Pod list is expected while suspended.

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

Check that train-a-01 still occupies eight cards.

---

View full manifests (optional)

**Job · tenant-a train-a-02**

`cat /opt/kueue-labs/resources/train-a-02.yaml`{{exec}}
