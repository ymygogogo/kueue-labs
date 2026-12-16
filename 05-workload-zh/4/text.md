## 核对归属关系

先打印 Job UID，再找出拥有相同 owner UID 的那一行。

```
kubectl get job train-a-02 -n tenant-a -o jsonpath='{.metadata.uid}{"\n"}'
kubectl get workloads -n tenant-a -o custom-columns=NAME:.metadata.name,OWNER:.metadata.ownerReferences[0].uid
```{{exec}}

**预期结果**

> 只有一个 Workload 归属于该 Job。

删除重建可以复用名称，UID 会变。

**排查建议**

检查 Workload 的 metadata.ownerReferences。

`lab check 4`{{exec}}
