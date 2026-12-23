## 验收安装清单

安装命令结束后，平台是否具备管理 Job 的能力？分别从进程、API 和权限收集证据。

### 控制器在哪里？

核对 Namespace、部署副本和 Pod 的 NODE。

```
kubectl get ns kueue-system
kubectl get deploy,pods -n kueue-system -o wide
kubectl get pods -n kube-system -l app=kwok-controller -o wide
kubectl logs -n kueue-system deploy/kueue-controller-manager --tail=10
```{{exec}}

两个控制器都应 Ready，节点名不以 gpu- 开头。日志用于找协调错误，空日志不能证明健康。

### API 能否识别资源？

分别看 CRD 定义和服务端提供的资源。

```
kubectl get crd | grep kueue.x-k8s.io
kubectl api-resources --api-group=kueue.x-k8s.io
kubectl explain workload.spec.queueName
```{{exec}}

**预期字段示意（节选）**

```text
RESOURCE        NAMESPACED
clusterqueues   false
localqueues     true
workloads       true
```

看 NAMESPACED 列。ClusterQueue、ResourceFlavor 属于集群，LocalQueue、Workload 属于 Namespace。queueName 在本实验指向本地入口。

### 谁在协调，按什么策略？

找 Deployment 使用的服务账号、RBAC 绑定和集成配置。

```
kubectl get deploy kueue-controller-manager -n kueue-system -o jsonpath='{.spec.template.spec.serviceAccountName}{"\n"}'
kubectl get clusterrolebindings -o name | grep kueue
kubectl get cm kueue-manager-config -n kueue-system -o json | jq -r '.data[]'
```{{exec}}

检查 integrations 中的 batch/job。绑定名只提供线索，若日志报 Forbidden，应检查具体 binding 的 subjects 与 roleRef。

**预期结果**

> 两种控制器都在真实 Worker，核心 API 可发现。

Deployment 可用、API 已注册和 Webhook 可调用需要分别验证。

**排查建议**

缺 API 时先查 CRD 的 Established。Pod 重启时查看 logs --previous。
