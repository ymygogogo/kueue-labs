Trigger the completion Stage for six. The real Job controller records success and queue usage drops to 4 while four keeps running.

**Troubleshooting**

Inspect lab inspect stages and the Workload Finished condition.

```
lab job complete six -n tenant-a
kubectl wait -n tenant-a job/six --for=condition=Complete --timeout=90s
lab status
```{{exec}}

`lab check 5`{{exec}}
