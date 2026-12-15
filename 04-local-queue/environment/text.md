Inspect the plan first. **Missing** means an object needs to be created. **Present** only confirms it exists.

Choose **one** installation path.

- **A · Guided** — Install KWOK, the virtual nodes, Kueue and the prerequisites, then skip to C.
- **B · Manual** — Install KWOK and its Stages, then create the nodes. Download Kueue, verify SHA-256 and review the object counts. Apply the manifest and any chapter resources in order.

CRDs register APIs. RBAC grants the controller access. The Deployment runs the controller and a Service routes webhook requests.

**C · Verify** — Expect an available controller, a ready webhook and active queues where configured. If CHECK fails, inspect the endpoints with `lab inspect webhook` and retry after reconciliation.
`lab plan --full`{{exec}}

## A · Guided install

`lab install`{{exec}}

## B · Manual install

```
cd /opt/kueue-labs || exit 1
lab prepare &&
kubectl apply --server-side -f controller.yaml &&
kubectl wait crd/stages.kwok.x-k8s.io --for=condition=Established --timeout=60s &&
lab check kwok &&
kubectl apply -f stages.yaml &&
lab check stages &&
kubectl apply -f nodes/ &&
lab check nodes &&
lab gpu
```{{exec}}

```
cd /opt/kueue-labs || exit 1
curl -fL --retry 2 --max-time 45 "https://github.com/kubernetes-sigs/kueue/releases/download/v0.21.1/manifests.yaml" -o manual.yaml &&
lab verify-manifest /opt/kueue-labs/manual.yaml &&
grep '^kind:' manual.yaml | sort | uniq -c &&
mv manual.yaml manifests.yaml
```{{exec}}

```
cd /opt/kueue-labs || exit 1
lab compatible &&
lab prepare-kueue &&
kubectl apply --server-side -f kueue.yaml &&
kubectl wait -n kueue-system --for=condition=Available deployment/kueue-controller-manager --timeout=300s
kubectl -n kueue-system get pods,svc,endpointslices
kubectl get crd | grep kueue
for attempt in {1..30}; do
  if lab check core; then break; fi
  echo "Webhook ($attempt/30)"
  sleep 2
done
lab check core
```{{exec}}

**a100**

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

`kubectl apply -f /opt/kueue-labs/resources/a100.yaml`{{exec}}

**h100**

```yaml
apiVersion: kueue.x-k8s.io/v1beta2
kind: ResourceFlavor
metadata:
  name: gpu-h100
spec:
  nodeLabels:
    labs.kueue.dev/node-type: virtual-gpu
    nvidia.com/gpu.product: NVIDIA-H100
  nodeTaints:
    - key: kwok.x-k8s.io/node
      value: fake
      effect: NoSchedule
```

`kubectl apply -f /opt/kueue-labs/resources/h100.yaml`{{exec}}

**expanded**

```yaml
apiVersion: kueue.x-k8s.io/v1beta2
kind: ClusterQueue
metadata:
  name: tenant-a-cq
spec:
  namespaceSelector:
    matchLabels:
      labs.kueue.dev/tenant: tenant-a
  resourceGroups:
    - coveredResources: [cpu, memory, nvidia.com/gpu]
      flavors:
        - name: gpu-a100
          resources:
            - name: cpu
              nominalQuota: "128"
            - name: memory
              nominalQuota: 1Ti
            - name: nvidia.com/gpu
              nominalQuota: "16"
```

`kubectl apply -f /opt/kueue-labs/resources/expanded.yaml`{{exec}}

**pool-b**

```yaml
apiVersion: kueue.x-k8s.io/v1beta2
kind: ClusterQueue
metadata:
  name: tenant-b-cq
spec:
  namespaceSelector:
    matchLabels:
      labs.kueue.dev/tenant: tenant-b
  resourceGroups:
    - coveredResources: [cpu, memory, nvidia.com/gpu]
      flavors:
        - name: gpu-h100
          resources:
            - name: cpu
              nominalQuota: "128"
            - name: memory
              nominalQuota: 1Ti
            - name: nvidia.com/gpu
              nominalQuota: "16"
```

`kubectl apply -f /opt/kueue-labs/resources/pool-b.yaml`{{exec}}
## C · Verify

```
lab inventory
lab status
lab check environment
```{{exec}}
