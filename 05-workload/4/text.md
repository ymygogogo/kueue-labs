Signal a clean exit. Expect Job Complete, Workload Finished and zero reserved and used quota.

**Troubleshooting**

Inspect conditions and flavorsUsage with lab inspect queues.

```
kubectl -n tenant-a exec job/training -- touch /tmp/done
kubectl -n tenant-a wait --for=condition=complete job/training --timeout=90s
kubectl -n tenant-a get jobs,workloads.kueue.x-k8s.io,pods
kubectl describe clusterqueue tenant-a-cq
```{{exec}}

`lab check 4`{{exec}}
