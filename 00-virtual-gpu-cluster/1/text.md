## Read the two budgets

A and B share hardware. Read TOTAL in lab gpu, then compare QUOTA and USED for the two queues. Count the A100 nodes.

```
lab gpu
lab quota
lab queues
```{{exec}}

**Expected result**

> 64 GPUs, 32 A100. Both queues use 0/8.

FREE in lab gpu counts unrequested cards on nodes. In lab quota it counts the queue budget left after reservations. The teams have no sharing agreement.

**Troubleshooting**

Check that both queues use gpu-a100 and have an active default LocalQueue.

`lab check 1`{{exec}}
