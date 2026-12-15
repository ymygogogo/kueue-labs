Inspect image, identity and backends. RBAC grants access to a service account. A ConfigMap stores controller policy. Expect an available replica and ready endpoint.

**Troubleshooting**

Check lab inspect webhook and Pod events.

```
kubectl -n kueue-system get deploy,sa,configmaps,svc,endpointslices -o wide
kubectl -n kueue-system logs deploy/kueue-controller-manager --tail=12
lab check webhook
```{{exec}}

`lab check 1`{{exec}}
