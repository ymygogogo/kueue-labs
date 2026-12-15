Find the controller on the real worker. The webhook processes incoming Job requests. The controller watches changes over time. EndpointSlices identify available backends.

```
lab nodes
kubectl get pods -n kueue-system -o wide
kubectl -n kueue-system get deploy,sa,configmaps,svc,endpointslices -o wide
kubectl -n kueue-system logs deploy/kueue-controller-manager --tail=12
lab check webhook
```{{exec}}

**Expected result**

> Controller READY 1/1 on the real worker. The webhook check succeeds.

**Troubleshooting**

Check lab inspect webhook and Pod events.

`lab check 1`{{exec}}
