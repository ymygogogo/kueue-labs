# 环境准备 / Environment setup

双节点集群已由平台提供。后台只检查节点并准备工具。先查看计划，Missing 为待创建，Present 仅代表存在。点击下面的命令块执行。

<details>
<summary>English</summary>

The platform supplies two nodes. Bootstrap checks them and stages tools only. Inspect the plan first. Missing means absent, Present does not imply healthy. Click a command block to run it.

</details>

```
kubectl get nodes -o wide
kubectl get namespaces
lab plan --full
```{{exec}}

## A · 一键安装 / Guided install

首次学习建议跳到 B。选择 A 后直接去 C。 / First time? Try B. After A skip to C.

```
lab install
```{{exec}}

## B · 手动安装 / Manual installation

1. 下载固定版本并核验 SHA-256，按类型统计。CRD 注册 API，RBAC 授予服务账号权限，Deployment 管理控制器，Service 连接 Webhook。

<details>
<summary>English</summary>

Download the pinned release, verify SHA-256 and count objects by kind. CRDs register APIs, RBAC grants access to service accounts, the Deployment manages the controller and a Service routes webhook requests.

</details>

```
cd /opt/kueue-labs || exit 1
curl -fL --retry 2 --max-time 45 "https://github.com/kubernetes-sigs/kueue/releases/download/v0.21.1/manifests.yaml" -o manual.yaml &&
lab verify-manifest /opt/kueue-labs/manual.yaml &&
grep '^kind:' manual.yaml | sort | uniq -c &&
mv manual.yaml manifests.yaml
```{{exec}}
2. 服务端应用清单并等待控制器。检查就绪后端和模拟请求，失败时检查 lab inspect webhook。
Apply server-side and wait. Check ready endpoints and a dry-run request. On failure inspect lab inspect webhook.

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
## C · 检查安装结果 / Inspect installation
确认 Controller 可用、Webhook 就绪和队列 Active。未收敛时稍后重新 CHECK。
Expect an available controller, ready webhook and active queues where applicable. Retry CHECK after reconciliation.

```
lab inventory
lab status
lab check environment
```{{exec}}
