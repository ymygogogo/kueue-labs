先查看安装计划。**Missing** 表示待创建，**Present** 仅表示对象存在。

选择**一种**安装方式。

- **A · 一键安装** — 安装 KWOK、虚拟节点、Kueue 和本章依赖，完成后直接跳到 C。
- **B · 手动安装** — 安装 KWOK 及 Stage，创建虚拟节点。下载 Kueue 清单，核验 SHA-256 并查看各类对象数量。按顺序应用安装清单和本章依赖。

CRD 注册 API，RBAC 授予控制器权限，Deployment 运行控制器，Service 转发 Webhook 请求。

**C · 验证** — 预期控制器可用、Webhook 就绪，已配置的队列为 Active。若 CHECK 失败，运行 `lab inspect webhook` 检查后端，等待状态更新后重试。
`lab plan --full`{{exec}}

## A · 一键安装

`lab install`{{exec}}

## B · 手动安装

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
## C · 验证

```
lab inventory
lab status
lab check environment
```{{exec}}
