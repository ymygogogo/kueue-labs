## Confirm placement

Which virtual node now hosts the experiment?

```
lab check 9
lab trace train-a-02 -n tenant-a
lab gpu
```{{exec}}

**Expected result**

> The original Job owns a Running Pod on an A100 node.

A node name proves binding. Running here is simulated and no training code executes.

**Troubleshooting**

For a Pending Pod inspect PodScheduled and events.
