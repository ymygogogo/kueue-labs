## Read the control policy

Find the service account, policy and the scope of four core APIs. Follow a namespace request into a shared budget.

```
kubectl -n kueue-system get deploy kueue-controller-manager -o jsonpath='{.spec.template.spec.serviceAccountName}'
echo
kubectl get clusterrolebindings -o name | grep kueue
kubectl -n kueue-system get cm kueue-manager-config -o json | jq -r '.data[]' | head -30
kubectl api-resources --api-group=kueue.x-k8s.io
```{{exec}}

**Expected result**

> LocalQueue and Workload are namespaced. ResourceFlavor and ClusterQueue are cluster scoped.

CRDs register APIs. RBAC grants the service account access. A ConfigMap supplies controller settings.

**Troubleshooting**

Use lab inventory --crds and lab inspect config.

`lab check 3`{{exec}}
