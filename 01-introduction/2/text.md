## Dry-run before onboarding

Separate admission-time mutations from later reconciliation.

### Trace the webhook backend

Mutating hooks can change objects and validating hooks can reject them. Inspect rules, services and backend addresses.

```
kubectl get mutatingwebhookconfiguration kueue-mutating-webhook-configuration -o json |
  jq '.webhooks[] | select(.rules[]?.resources[]?=="jobs") | {name,service:.clientConfig.service,rules}'
kubectl get validatingwebhookconfigurations | grep kueue
kubectl get svc,endpointslices -n kueue-system
```{{exec}}

Read operations and service.name for Jobs. Follow the Service to populated EndpointSlice addresses.

### Two dry runs, identical input

Remove the namespace and set suspend=false while retaining queue-name. Compare local and server results.

```
sed '/namespace: tenant-a/d;s/suspend: true/suspend: false/' /opt/kueue-labs/resources/train-a-01.yaml |
  kubectl create -n default --dry-run=client -f - -o json | jq .spec.suspend
sed '/namespace: tenant-a/d;s/suspend: true/suspend: false/' /opt/kueue-labs/resources/train-a-01.yaml |
  kubectl create -n default --dry-run=server -f - -o json | jq .spec.suspend
kubectl get jobs -n default
```{{exec}}

**Expected fields (abridged)**

```text
false
true
```

Expect false then true. No train-a-01 is saved in default. This test needs no running container.

### Enroll only A

Give both teams namespaces but only A an eight-A100 pool and default queue. Create dependencies in order.

```yaml
apiVersion: kueue.x-k8s.io/v1beta2
kind: ResourceFlavor
metadata:
  name: gpu-a100
spec:
  nodeLabels:
    labs.kueue.dev/node-type: virtual-gpu
    nvidia.com/gpu.product: NVIDIA-A100
  nodeTaints:
    - key: kwok.x-k8s.io/node
      value: fake
      effect: NoSchedule
```

```
kubectl apply -f /opt/kueue-labs/resources/tenant-a.yaml
kubectl apply -f /opt/kueue-labs/resources/tenant-b.yaml
kubectl apply -f /opt/kueue-labs/resources/gpu-a100.yaml
kubectl apply -f /opt/kueue-labs/resources/team-a-clusterqueue.yaml
kubectl apply -f /opt/kueue-labs/resources/team-a-localqueue.yaml
kubectl wait -n tenant-a --for=condition=Active localqueue/default --timeout=60s
kubectl get localqueues -A
kubectl get clusterqueues
```{{exec}}

Follow tenant-a/default → tenant-a-cq → gpu-a100. B has no LocalQueue and serves as a control.

**Expected result**

> The dry run returns suspend=true without saving the Job. Only A has default.

The webhook mutates the API request. A nonpersisted Job does not trigger subsequent Workload reconciliation.

**Troubleshooting**

Inspect service selectors, EndpointSlice readiness and certificate errors.

**Optional shortcut** · `lab queues` lists both cluster and namespaced queues.
