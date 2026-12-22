## Read the control policy

Find the service account, policy and the scope of four core APIs. Follow a namespace request into a shared budget.

Separate namespace scope, default queue assignment and `manageJobsWithoutQueueName`. Inspect the mounted configuration and API defaults for this version. An omitted field may use a default.

**Inspect with kubectl**

```
kubectl -n kueue-system get deploy kueue-controller-manager -o jsonpath='{.spec.template.spec.serviceAccountName}'
echo
kubectl get clusterrolebindings -o name | grep kueue
kubectl -n kueue-system get cm kueue-manager-config -o json | jq -r '.data[]'
kubectl api-resources --api-group=kueue.x-k8s.io
kubectl get mutatingwebhookconfigurations
```{{exec}}

**Expected result**

> LocalQueue and Workload are namespaced. ResourceFlavor and ClusterQueue are cluster scoped.

CRDs register APIs. RBAC grants the service account access. A ConfigMap supplies controller settings.

NAMESPACED tells you when to pass -n. Follow the ServiceAccount into binding subjects and roleRef. A binding name alone cannot prove permission.

**Verify**

```
lab check 3
```{{exec}}

**Troubleshooting**

Use `kubectl get crd workloads.kueue.x-k8s.io`. If Forbidden, check access with `kubectl auth can-i get crd`.
