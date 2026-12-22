## 查看控制器策略和权限

找出运行身份、控制策略以及四种 API 的作用域，沿着命名空间请求追踪到集群预算。

分开核对命名空间管理范围、default 队列自动填充和 `manageJobsWithoutQueueName`。结合当前版本检查挂载配置与默认值，配置文件省略某项不意味着关闭。

**用 kubectl 观察**

```
kubectl -n kueue-system get deploy kueue-controller-manager -o jsonpath='{.spec.template.spec.serviceAccountName}'
echo
kubectl get clusterrolebindings -o name | grep kueue
kubectl -n kueue-system get cm kueue-manager-config -o json | jq -r '.data[]'
kubectl api-resources --api-group=kueue.x-k8s.io
kubectl get mutatingwebhookconfigurations
```{{exec}}

**预期结果**

> LocalQueue 和 Workload 属于命名空间，ResourceFlavor 和 ClusterQueue 属于集群。

CRD 注册 API，RBAC 向服务账号授权，ConfigMap 提供控制策略。

看 NAMESPACED 决定是否传 -n。将 ServiceAccount 与绑定的 subjects、roleRef 对照。只看绑定名称无法证明权限。

**验证**

```
lab check 3
```{{exec}}

**排查建议**

用 `kubectl get crd workloads.kueue.x-k8s.io` 查注册状态。遇到 Forbidden 时用 `kubectl auth can-i get crd` 核实权限。
