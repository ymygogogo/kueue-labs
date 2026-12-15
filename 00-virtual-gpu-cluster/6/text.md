Change the running Pod’s action label from hold to complete. The KWOK Stage reports success, the Job controller marks Complete and Kueue releases all 8 GPUs. This models an exit for policy testing.

```
lab job complete train -n tenant-a
kubectl wait -n tenant-a job/train --for=condition=Complete --timeout=90s
lab gpu
lab status
```{{exec}}

**Expected result**

> train → Complete · queue usage 0 · FREE 64

**Troubleshooting**

Wait for Running before issuing the command. Inspect lab inspect stages if it stalls.

`lab check 6`{{exec}}
