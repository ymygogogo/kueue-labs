The Job controller creates a Pod and the scheduler binds it. Expect Running and a Training log. The container waits for your completion signal.

**Troubleshooting**

Inspect kubectl -n tenant-a describe pods.

```
kubectl -n tenant-a wait --for=create pod -l batch.kubernetes.io/job-name=training --timeout=60s
kubectl -n tenant-a wait --for=condition=Ready pod -l batch.kubernetes.io/job-name=training --timeout=120s
kubectl -n tenant-a get pods -o wide
kubectl -n tenant-a logs job/training
kubectl -n tenant-a get events --sort-by=.metadata.creationTimestamp
```{{exec}}

`lab check 3`{{exec}}
