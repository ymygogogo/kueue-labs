A product label distinguishes the two pools. Expect 32 GPUs per model, with at most 8 per node. Scheduling uses allocatable capacity and requests.

**Troubleshooting**

Check allocatable on a single node with kubectl describe node gpu-h100-01.

```
lab nodes
lab gpu
```{{exec}}

`lab check 1`{{exec}}
