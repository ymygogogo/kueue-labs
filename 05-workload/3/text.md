## Submit the experiment

Will Kubernetes create a Pod immediately? Save the Job UID locally for comparison.

```
kubectl apply -f /opt/kueue-labs/resources/train-a-02.yaml
lab remember train-a-02 -n tenant-a
lab check 3
lab trace train-a-02 -n tenant-a
```{{exec}}

**Expected result**

> suspended=true, WaitingForQuota, pod=-.

A suspended Job creates no new Pods. The scheduler has nothing to place.

**Troubleshooting**

Check that train-a-01 still occupies eight cards.

---

View full manifests (optional)

**Job · tenant-a train-a-02**

`cat /opt/kueue-labs/resources/train-a-02.yaml`{{exec}}
