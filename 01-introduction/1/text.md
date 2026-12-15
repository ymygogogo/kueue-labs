查看镜像、运行身份和后端。ServiceAccount 通过 RBAC 获权，ConfigMap 保存控制策略。预期有可用副本和就绪 Endpoint。

<details>
<summary>English</summary>

Inspect image, identity and backends. RBAC grants access to a service account. A ConfigMap stores controller policy. Expect an available replica and ready endpoint.

</details>

```
kubectl -n kueue-system get deploy,sa,configmaps,svc,endpointslices -o wide
kubectl -n kueue-system logs deploy/kueue-controller-manager --tail=12
lab check webhook
```{{exec}}

### 验证与排查 / Check and troubleshoot

`lab check 1`{{exec}}

查看 lab inspect webhook 和 Pod 事件。

<details>
<summary>English</summary>

Check lab inspect webhook and Pod events.

</details>
