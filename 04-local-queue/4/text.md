Restore the tenant label. Expect the original probe to be admitted without deletion.

**Troubleshooting**

Inspect conditions and flavorsUsage with lab inspect queues.

```
kubectl label ns tenant-b labs.kueue.dev/tenant=tenant-b --overwrite
kubectl get workloads.kueue.x-k8s.io -A
```{{exec}}

`lab check 4`{{exec}}
