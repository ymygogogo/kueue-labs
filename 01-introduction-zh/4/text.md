## 搭建最小准入路径

创建两个命名空间，只有 A 拥有 default 入口，指向八卡 A100 队列。

```
kubectl apply -f /opt/kueue-labs/resources/tenant-a.yaml
kubectl apply -f /opt/kueue-labs/resources/tenant-b.yaml
kubectl apply -f /opt/kueue-labs/resources/gpu-a100.yaml
kubectl apply -f /opt/kueue-labs/resources/team-a-clusterqueue.yaml
kubectl apply -f /opt/kueue-labs/resources/team-a-localqueue.yaml
lab check 4
lab queues
lab quota
```{{exec}}

**预期结果**

> 只有 tenant-a/default 存在，对应集群队列已激活。

namespaceSelector 控制集群队列的适用范围，B 没有默认入口。

**排查建议**

用 kubectl describe localqueue default -n tenant-a 查看关联。

---

查看完整清单（可选）

**Namespace ·  tenant-a**

`cat /opt/kueue-labs/resources/tenant-a.yaml`{{exec}}

**Namespace ·  tenant-b**

`cat /opt/kueue-labs/resources/tenant-b.yaml`{{exec}}

**ResourceFlavor ·  gpu-a100**

`cat /opt/kueue-labs/resources/gpu-a100.yaml`{{exec}}

**ClusterQueue ·  tenant-a-cq**

`cat /opt/kueue-labs/resources/team-a-clusterqueue.yaml`{{exec}}

**LocalQueue · tenant-a default**

`cat /opt/kueue-labs/resources/team-a-localqueue.yaml`{{exec}}
