The scheduler chooses one A100 node. KWOK reports Running while the action label is hold. There is no training process or container log to inspect.

**Troubleshooting**

Read PodScheduled and compare the assigned node with lab nodes.

```
kubectl describe pods -n tenant-a -l job-name=train
lab gpu
```{{exec}}

`lab check 3`{{exec}}
