## Audit the installation

Can the platform manage Jobs after installation? Inspect processes, APIs and permissions.

### Where are the controllers?

Inspect namespace, replicas and Pod NODE.

```
kubectl get ns kueue-system
kubectl get deploy,pods -n kueue-system -o wide
kubectl get pods -n kube-system -l app=kwok-controller -o wide
kubectl logs -n kueue-system deploy/kueue-controller-manager --tail=10
```{{exec}}

Both controllers should be Ready off the gpu- nodes. Check logs for reconciliation errors. Silence alone proves little.

### Are the APIs registered?

Compare CRD definitions with discovery.

```
kubectl get crd | grep kueue.x-k8s.io
kubectl api-resources --api-group=kueue.x-k8s.io
kubectl explain workload.spec.queueName
```{{exec}}

**Expected fields (abridged)**

```text
RESOURCE        NAMESPACED
clusterqueues   false
localqueues     true
workloads       true
```

Read NAMESPACED. ClusterQueue and ResourceFlavor are cluster scoped. LocalQueue and Workload are namespaced. Here queueName references the local entry.

### Who reconciles and under which policy?

Identify the service account, RBAC bindings and integration config.

```
kubectl get deploy kueue-controller-manager -n kueue-system -o jsonpath='{.spec.template.spec.serviceAccountName}{"\n"}'
kubectl get clusterrolebindings -o name | grep kueue
kubectl get cm kueue-manager-config -n kueue-system -o json | jq -r '.data[]'
```{{exec}}

Look for batch/job under integrations. Binding names are clues. On Forbidden inspect subjects and roleRef on the actual binding.

**Expected result**

> Both controllers run on the real worker and core APIs are discoverable.

Deployment availability, API registration and webhook reachability require separate evidence.

**Troubleshooting**

For missing APIs inspect CRD Established. Use logs --previous on restart.
