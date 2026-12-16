## Read the reservation decision

Find the condition explaining why the experiment must wait.

```
lab workloads
lab quota
kubectl get events -n tenant-a --sort-by=.metadata.creationTimestamp
```{{exec}}

**Expected result**

> QuotaReserved is False. Four waiting cards do not raise USED above 8.

Conditions describe current state. Events may expire or be combined.

**Troubleshooting**

Read the Workload conditions with kubectl describe workload -n tenant-a.

`lab check 5`{{exec}}
