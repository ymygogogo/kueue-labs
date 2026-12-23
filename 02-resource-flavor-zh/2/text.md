## 谁决定任务使用哪种卡？

用三份两卡任务做实验。前两份指定不同型号，最后一份允许平台选择。

### 限定型号

比较 nodeSelector 和 tolerations。容忍污点只解除限制，型号仍由选择条件约束。

```
grep -E 'product|tolerations|kwok.x' /opt/kueue-labs/resources/train-{a100,h100}.yaml
kubectl apply -f /opt/kueue-labs/resources/train-a100.yaml
kubectl apply -f /opt/kueue-labs/resources/train-h100.yaml
kubectl wait -n tenant-a --for=jsonpath='{.status.active}'=1 job/train-a100 --timeout=90s
kubectl wait -n tenant-a --for=jsonpath='{.status.active}'=1 job/train-h100 --timeout=90s
kubectl get workloads.kueue.x-k8s.io -n tenant-a -o json | jq '.items[] |
  {job:.metadata.ownerReferences[0].name,cq:.status.admission.clusterQueue,
   assignment:.status.admission.podSetAssignments[]?}'
```{{exec}}

按 job 找 assignment.flavors 中的 GPU 键。两个 resourceUsage 各为 2。

### 让平台选择

确认第三份模板只限制虚拟节点，提交后再读服务端保存的选择条件。

```
grep -A3 nodeSelector /opt/kueue-labs/resources/train-auto.yaml
kubectl apply -f /opt/kueue-labs/resources/train-auto.yaml
kubectl wait -n tenant-a --for=jsonpath='{.status.active}'=1 job/train-auto --timeout=90s
kubectl get job train-auto -n tenant-a -o json | jq .spec.template.spec.nodeSelector
kubectl get workloads.kueue.x-k8s.io -n tenant-a -o json | jq '.items[] |
  {job:.metadata.ownerReferences[0].name,cq:.status.admission.clusterQueue,
   assignment:.status.admission.podSetAssignments[]?}'
```{{exec}}

**预期字段示意（节选）**

```text
train-auto
  nvidia.com/gpu: gpu-a100
  nvidia.com/gpu.product: NVIDIA-A100
```

train-auto 获批 gpu-a100，Job 中出现 NVIDIA-A100。

### 检查落点和用量

按 Pod 的 NODE 回查节点型号，再核对两份用量。

```
kubectl get pods -n tenant-a -o wide
kubectl get nodes -L nvidia.com/gpu.product
kubectl get clusterqueue tenant-a-cq -o json |
  jq '.status | {pendingWorkloads,admittedWorkloads,flavorsReservation,flavorsUsage}'
```{{exec}}

两份 A100 任务各占两卡，一份 H100 任务占两卡。

**预期结果**

> A100 计 4 卡，H100 计 2 卡。

本例两个 Flavor 都有余量，未指定型号的任务采用当前顺序下首个可满足的 Flavor。

**排查建议**

若型号异常，比较源文件、分配结果和节点标签。
