不重新提交 four。将 UID 与排队时的记录对照，沿着准入结果找到已绑定的 Pod，再算一算团队还可使用几张卡。

```
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPENDED:.spec.suspend
kubectl get pods -n tenant-a -o wide
kubectl describe clusterqueue tenant-a-cq
lab gpu
```{{exec}}

**预期结果**

> four 的 UID 不变，suspend=false，Pod 变为 Running，团队用量降至 4/8。

**排查建议**

若仍在排队，检查 train 的 Finished、four 的 QuotaReserved 及队列事件。

`lab check 10`{{exec}}
