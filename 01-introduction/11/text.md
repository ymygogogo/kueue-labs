Finish four and compare the queue counters with the node requests. Completed Job objects remain available for inspection after quota is released.

```
lab job complete four -n tenant-a
kubectl wait -n tenant-a job/four --for=condition=Complete --timeout=90s
kubectl get jobs,workloads -n tenant-a
kubectl describe clusterqueue tenant-a-cq
lab gpu
```{{exec}}

**Expected result**

> Both Jobs Complete · GPU reservation 0 · FREE 64

**Troubleshooting**

Inspect both Workloads for Finished and give the queue controller time to update its counters.

`lab check 11`{{exec}}
