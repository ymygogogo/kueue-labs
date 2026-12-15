Restore the label without resubmitting. Expect the same test-b Job to start on H100. Tenant B uses 9 GPUs while A remains at 8.

**Troubleshooting**

Inspect Workload events and LocalQueue status if reconciliation stalls.

```
kubectl label ns tenant-b labs.kueue.dev/tenant=tenant-b --overwrite
lab jobs
lab status
```{{exec}}

`lab check 4`{{exec}}
