## 核对归属关系

先打印 Job UID，再找出拥有相同 owner UID 的那一行。

**用 kubectl 观察**

```
uid=$(kubectl get job train-a-02 -n tenant-a -o jsonpath='{.metadata.uid}')
echo "$uid"
kubectl get workloads.kueue.x-k8s.io -n tenant-a -o json |
  jq --arg uid "$uid" '
    .items[] | select(any(.metadata.ownerReferences[]?;
      .controller and .kind=="Job" and .uid==$uid)) |
    {name:.metadata.name,queue:.spec.queueName,
     sets:[.spec.podSets[]|{name,count,
       requests:.template.spec.containers[].resources.requests}],
     conditions:.status.conditions,admission:.status.admission}'
kubectl get pods -n tenant-a -l "batch.kubernetes.io/controller-uid=$uid" -o wide
```{{exec}}

**预期结果**

> 只有一个 Workload 归属于该 Job。

删除重建可以复用名称，UID 会变。

Workload 和 Pod 都可以将 Job 作为控制器引用。PodSet 描述一组相同的请求。推演一下，1 个 Pod × 4 卡与 4 个 Pod × 1 卡总数相同，只有前者必须在同一台机器找齐四卡。

**验证**

```
lab check 4
```{{exec}}

**排查建议**

检查 Workload 的 metadata.ownerReferences。
