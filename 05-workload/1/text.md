## Check the starting budget

Before the experiment, how many cards can this queue reserve?

```
lab queues
lab quota
```{{exec}}

**Expected result**

> tenant-a-cq has eight free A100s.

LocalQueue default routes this namespace to the team budget.

**Troubleshooting**

Check Active on both queues.

`lab check 1`{{exec}}
