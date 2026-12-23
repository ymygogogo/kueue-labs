## 建立两份任务的身份记录

预训练独占八卡，微调申请四卡。用两份 Job 的 UID 找出对应申请。

### 读提交入口和预算

查看入口、预算和空闲状态，再阅读下一节的 Job。

```
kubectl get localqueues -A
kubectl get clusterqueues
kubectl describe clusterqueue tenant-a-cq
```{{exec}}

queue-name 指向 default。suspend 控制暂停。此处未写 parallelism、completions，普通单次 Job 各默认为 1。requests 按每个 Pod 计。

### 启动八卡预训练

先让 train-a-01 占满 A 队。active=1 表示 Job 已有活动 Pod，继续核对节点绑定。

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: train-a-01
  namespace: tenant-a
  labels:
    kueue.x-k8s.io/queue-name: default
spec:
  suspend: true
  template:
    metadata:
      labels:
        labs.kueue.dev/simulation: gpu-job
        labs.kueue.dev/action: hold
    spec:
      restartPolicy: Never
      nodeSelector:
        labs.kueue.dev/node-type: virtual-gpu
      tolerations:
        - key: kwok.x-k8s.io/node
          operator: Equal
          value: fake
          effect: NoSchedule
      containers:
        - name: train
          image: busybox:1.37.0
          command: ["sleep", "3600"]
          resources:
            requests: {cpu: "16", memory: 128Gi, nvidia.com/gpu: "8"}
            limits: {cpu: "16", memory: 128Gi, nvidia.com/gpu: "8"}
```

```
kubectl apply -f /opt/kueue-labs/resources/train-a-01.yaml
kubectl wait -n tenant-a --for=jsonpath='{.status.active}'=1 job/train-a-01 --timeout=90s
kubectl get workloads.kueue.x-k8s.io -n tenant-a
kubectl get pods -n tenant-a -o wide
kubectl get clusterqueue tenant-a-cq -o json |
  jq '.status | {pendingWorkloads,admittedWorkloads,flavorsReservation,flavorsUsage}'
```{{exec}}

找 Admitted、Pod 的 NODE、gpu-a100 的 total=8。Pod 刚创建时可能还没有 NODE，重查 Pod 即可。

### 提交四卡微调

第二个请求也走 tenant-a/default。先看 UID 和暂停状态，再看 Pod。

`lab remember` · 按名称和命名空间将 Job UID 写入实验目录。同名重建后 UID 改变，后续检查会失败。

```
kubectl apply -f /opt/kueue-labs/resources/train-a-02.yaml
lab remember train-a-02 -n tenant-a
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
kubectl get pods -n tenant-a -l batch.kubernetes.io/job-name=train-a-02
```{{exec}}

train-a-02 保持 suspend=true，没有 Pod。两个 Job 的 UID 不同，即使队列名相同也要分别追踪。

### 沿 UID 找到申请

先记 Job UID，再读同一 Namespace 内 Workload 的 ownerReferences。只认 kind=Job 且 controller=true 的匹配项。

```
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
kubectl get workloads.kueue.x-k8s.io -n tenant-a -o json | jq '.items[] |
  {name:.metadata.name,owner:.metadata.ownerReferences,queue:.spec.queueName}'
```{{exec}}

**预期字段示意（节选）**

```text
kind: Job
name: train-a-02
uid: <uid-2>
controller: true
```

两个 Workload 的 queue 都是 default。删除重建会改变 UID，仅凭名称可能关联到旧对象。

**预期结果**

> 两份 Job 各有一个 Workload，只有预训练有活动 Pod。

Workload 和 Pod 都由 Job 关联。资源名称和创建时间相近不能证明归属。

**排查建议**

若 UID 对不上，检查 Namespace 及 Job 是否被重建。
