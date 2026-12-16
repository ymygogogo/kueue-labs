## Watch controllers reconcile

Release eight GPUs. Follow the events for the waiting Job and inspect the Pod node.

```
lab job complete train-a-01 -n tenant-a
lab check 8
lab trace train-default -n tenant-a
kubectl get events -n tenant-a --sort-by=.metadata.creationTimestamp | tail -12
```{{exec}}

**Expected result**

> Admitted=True · suspended=false · Pod Running · queue usage 4.

Kueue resumes the Job. The Job controller creates a Pod and kube-scheduler binds it. Events may expire, so verify conditions too.

**Troubleshooting**

Inspect kubectl describe workloads -n tenant-a.
