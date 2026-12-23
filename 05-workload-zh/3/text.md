## 追踪原任务恢复和落点

研发不允许重提。跟踪恢复前后的 UID、条件和节点。

### 释放占用并跟踪恢复

先记住四卡任务的 UID。只模拟八卡任务结束，等待四卡 Job 创建活动 Pod。

`lab job complete` · 输入 Job 名和命名空间。核对 UID、运行状态、虚拟节点和资源版本后修改现有模拟 Pod 的 action 标签，触发 KWOK 上报成功。

```
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
lab job complete train-a-01 -n tenant-a
kubectl wait -n tenant-a --for=condition=Complete job/train-a-01 --timeout=90s
kubectl wait -n tenant-a --for=jsonpath='{.status.active}'=1 job/train-a-02 --timeout=90s
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
```{{exec}}

train-a-01 Complete，train-a-02 的 UID 未变，suspend 从 true 变为 false。

### 检查准入结果

从 Workload 读 Flavor 和 resourceUsage，再检查恢复后的 Job 模板。

```
kubectl get workloads.kueue.x-k8s.io -n tenant-a -o json | jq '.items[] |
  {job:.metadata.ownerReferences[0].name,cq:.status.admission.clusterQueue,
   assignment:.status.admission.podSetAssignments[]?}'
kubectl get job train-a-02 -n tenant-a -o json | jq .spec.template.spec.nodeSelector
```{{exec}}

gpu-a100 分配 4 卡，Job 的型号条件出现 NVIDIA-A100。选择条件只描述允许的节点。

### 核对实际落点

按 controller-uid 过滤 Pod，比较 nodeName 与节点型号。

```
kubectl get pods -n tenant-a -l "batch.kubernetes.io/controller-uid=$(kubectl get job train-a-02 -n tenant-a -o jsonpath='{.metadata.uid}')" -o wide
kubectl get nodes -L nvidia.com/gpu.product
kubectl get events -n tenant-a --sort-by=.metadata.creationTimestamp | tail -12
```{{exec}}

**预期字段示意（节选）**

```text
NAME                  STATUS   NODE
train-a-02-<suffix>   Running  gpu-a100-<id>
```

NODE 应对应 A100，Pod 为 Running。真实运行环境还要确认容器 Ready 和应用日志。

**预期结果**

> 原四卡任务准入，Pod 绑定到 A100。

预留、准入、恢复 Job、创建 Pod、绑定是不同环节。状态可能很快收敛。

**排查建议**

已准入但未绑定时执行 kubectl describe pods -n tenant-a。

**可选捷径** · `lab trace train-a-02 -n tenant-a` 根据 UID 汇总条件与最新 Pod，多副本需逐个检查。
