<details name="language">
<summary>简体中文</summary>

先查看安装计划。**Missing** 表示待创建，**Present** 仅表示对象存在。

选择**一种**安装方式。

- **A · 一键安装** — 安装 Kueue 和本章依赖，完成后直接跳到 C。
- **B · 手动安装** — 下载清单，核验 SHA-256 并查看各类对象数量。按顺序应用安装清单和本章依赖。

CRD 注册 API，RBAC 授予控制器权限，Deployment 运行控制器，Service 转发 Webhook 请求。

**C · 验证** — 预期控制器可用、Webhook 就绪，已配置的队列为 Active。若 CHECK 失败，运行 `lab inspect webhook` 检查后端，等待状态更新后重试。

</details>

<details name="language" open>
<summary>English</summary>

Inspect the plan first. **Missing** means an object needs to be created. **Present** only confirms it exists.

Choose **one** installation path.

- **A · Guided** — Install Kueue and the prerequisites, then skip to C.
- **B · Manual** — Download the release, verify SHA-256 and review the object counts. Apply the manifest and any chapter resources in order.

CRDs register APIs. RBAC grants the controller access. The Deployment runs the controller and a Service routes webhook requests.

**C · Verify** — Expect an available controller, a ready webhook and active queues where configured. If CHECK fails, inspect the endpoints with `lab inspect webhook` and retry after reconciliation.

</details>

`lab plan --full`{{exec}}

## A · Guided install

`lab install`{{exec}}

## B · Manual install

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
lab verify-manifest /opt/kueue-labs/manifests.yaml &&
kubectl apply --server-side -f manifests.yaml &&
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

**standard**

```yaml
apiVersion: kueue.x-k8s.io/v1beta2
kind: ResourceFlavor
metadata:
  name: standard
```

`kubectl apply -f /opt/kueue-labs/resources/standard.yaml`{{exec}}

**cq-a**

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
    - coveredResources: [cpu, memory]
      flavors:
        - name: standard
          resources:
            - name: cpu
              nominalQuota: 500m
            - name: memory
              nominalQuota: 128Mi
```

`kubectl apply -f /opt/kueue-labs/resources/cq-a.yaml`{{exec}}

**cq-b**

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
    - coveredResources: [cpu, memory]
      flavors:
        - name: standard
          resources:
            - name: cpu
              nominalQuota: 500m
            - name: memory
              nominalQuota: 128Mi
```

`kubectl apply -f /opt/kueue-labs/resources/cq-b.yaml`{{exec}}
## C · Verify

```
lab inventory
lab status
lab check environment
```{{exec}}
