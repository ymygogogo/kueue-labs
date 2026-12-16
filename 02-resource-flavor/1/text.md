## Count cards by model

Find nvidia.com/gpu.product. How many cards fit on one node?

```
lab nodes
lab gpu
```{{exec}}

**Expected result**

> Four nodes of each model, eight GPUs each.

Product labels distinguish nodes that advertise the same nvidia.com/gpu resource.

**Troubleshooting**

Check lab inspect kwok if nodes are absent.

`lab check 1`{{exec}}
