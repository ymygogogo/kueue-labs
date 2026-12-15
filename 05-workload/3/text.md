The scheduler chooses one A100 node. KWOK reports Running while the action label is hold. There is no training process or container log to inspect.

```
kubectl describe pods -n tenant-a -l job-name=train
lab gpu
```{{exec}}

**Expected result**

> PodScheduled=True · Running on gpu-a100-0x

**Troubleshooting**

Read PodScheduled and compare the assigned node with lab nodes.

`lab check 3`{{exec}}
