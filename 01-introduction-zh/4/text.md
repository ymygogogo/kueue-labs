## 搭建最小准入路径

创建两个命名空间，只有 A 拥有 default 入口，指向八卡 A100 队列。

**动手操作**

```
kubectl apply -f /opt/kueue-labs/resources/tenant-a.yaml
kubectl apply -f /opt/kueue-labs/resources/tenant-b.yaml
kubectl apply -f /opt/kueue-labs/resources/gpu-a100.yaml
kubectl apply -f /opt/kueue-labs/resources/team-a-clusterqueue.yaml
kubectl apply -f /opt/kueue-labs/resources/team-a-localqueue.yaml
```{{exec}}

**从命名空间找到队列入口**

```
kubectl get localqueues.kueue.x-k8s.io -A -o wide
```{{exec}}

**用 kubectl 观察**

```
kubectl describe clusterqueue.kueue.x-k8s.io tenant-a-cq
```{{exec}}

**预期结果**

> 只有 tenant-a/default 存在，对应集群队列已激活。

namespaceSelector 控制集群队列的适用范围，B 没有默认入口。

**用 lab 对照 · 只读**

`lab queues` · 同时列出两级队列。用命名空间和名称定位入口，沿 spec.clusterQueue 找预算。计数列的单位是 Workload，卡数要查资源明细。

`lab quota` · 按 CQ、Flavor 和 nvidia.com/gpu 名称对齐。QUOTA 取 nominalQuota，RESERVED 和 USED 分别取 status.flavorsReservation 和 flavorsUsage 中的 total。FREE = QUOTA − RESERVED，N/A 表示尚未报告。

```
lab queues
lab quota
```{{exec}}

**验证**

```
lab check 4
```{{exec}}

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
