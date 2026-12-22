## 恢复八卡预算

用量已低于 8。恢复原清单，观察仍在运行的四卡任务。

**独立排障** · **仅作共享推演。** 假设八卡队列能再借四卡，新请求预留后等待审批。为什么预留会是 12，准入仍是 8？

**动手操作**

```
kubectl apply -f /opt/kueue-labs/resources/team-a-clusterqueue.yaml
```{{exec}}

**用 kubectl 观察**

```
kubectl describe clusterqueue.kueue.x-k8s.io tenant-a-cq
kubectl get job train-a-02 -n tenant-a -o custom-columns=UID:.metadata.uid,SUSPEND:.spec.suspend
```{{exec}}

**预期结果**

> 配额 8，已用 4，剩余 4。

现有请求在两种预算下都能容纳。这里验证的是缩容后仍高于当前用量的场景。

第 3～8 步状态稳定后，GPU 的预留和准入量均依次为 `6 → 6 → 6 → 10 → 4 → 4`。

**用 lab 对照 · 只读**

`quota ← CQ status` `jobs ← Job UID` 

```
lab quota
lab jobs
```{{exec}}

**验证**

```
lab check 8
```{{exec}}

**排查建议**

缩容前确认 train-six 已完成。

---

查看完整清单（可选）

**ClusterQueue ·  tenant-a-cq**

`cat /opt/kueue-labs/resources/team-a-clusterqueue.yaml`{{exec}}
