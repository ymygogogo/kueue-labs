## 查看控制器策略和权限

找出运行身份、控制策略以及四种 API 的作用域，沿着命名空间请求追踪到集群预算。

```
kubectl -n kueue-system get deploy kueue-controller-manager -o jsonpath='{.spec.template.spec.serviceAccountName}'
echo
kubectl get clusterrolebindings -o name | grep kueue
kubectl -n kueue-system get cm kueue-manager-config -o json | jq -r '.data[]' | head -30
kubectl api-resources --api-group=kueue.x-k8s.io
```{{exec}}

**预期结果**

> LocalQueue 和 Workload 属于命名空间，ResourceFlavor 和 ClusterQueue 属于集群。

CRD 注册 API，RBAC 向服务账号授权，ConfigMap 提供控制策略。

**排查建议**

用 lab inventory --crds 和 lab inspect config 核对。

`lab check 3`{{exec}}
