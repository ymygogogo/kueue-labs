# 环境准备 / Environment setup

双节点集群已由平台提供。后台只检查节点并准备工具。先查看计划，Missing 为待创建，Present 仅代表存在。点击下面的命令块执行。

<details>
<summary>English</summary>

The platform supplies two nodes. Bootstrap checks them and stages tools only. Inspect the plan first. Missing means absent, Present does not imply healthy. Click a command block to run it.

</details>

```
kubectl get nodes -o wide
kubectl get namespaces
lab plan --full
```{{exec}}

## A · 一键安装 / Guided install

首次学习建议跳到 B。选择 A 后直接去 C。 / First time? Try B. After A skip to C.

```
lab install
```{{exec}}

## B · 手动安装 / Manual installation

1. 下载固定版本并核验 SHA-256，按类型统计。CRD 注册 API，RBAC 授予服务账号权限，Deployment 管理控制器，Service 连接 Webhook。

<details>
<summary>English</summary>

Download the pinned release, verify SHA-256 and count objects by kind. CRDs register APIs, RBAC grants access to service accounts, the Deployment manages the controller and a Service routes webhook requests.

</details>
