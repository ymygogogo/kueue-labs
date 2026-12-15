Delete the large Pod. The same extra Pod should bind to gpu-a100-01 and leave seven cards free there. Scheduling reacts to freed resources.

**Troubleshooting**

Check whether full is still terminating and inspect recent events.

```
kubectl delete pod full --ignore-not-found
kubectl wait pod/extra --for=condition=Ready --timeout=90s
lab gpu
```{{exec}}

`lab check 4`{{exec}}
