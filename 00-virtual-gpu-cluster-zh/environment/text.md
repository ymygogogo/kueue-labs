每个命令块单独执行。先用 `kubectl config current-context` 确认实验集群。安装前用 `lab plan --full` 下载并校验清单、读取 API 对照差异，不写集群。
先查看安装计划。**Missing** 表示待创建，**Present** 仅表示对象存在。

选择**一种**安装方式。

- **A · 一键安装** — 安装 KWOK、虚拟节点、Kueue 和本章依赖，完成后直接跳到 C。
- **B · 手动安装** — 安装 KWOK 及 Stage，创建虚拟节点。下载 Kueue 清单，核验 SHA-256 并查看各类对象数量。按顺序应用安装清单和本章依赖。

CRD 注册 API，RBAC 授予控制器权限，Deployment 运行控制器，Service 转发 Webhook 请求。

**C · 验证** — 预期控制器可用、Webhook 就绪，已配置的队列为 Active。若 CHECK 失败，运行 `lab inspect webhook` 检查后端，等待状态更新后重试。

手动路径中的 `lab prerequisite` 只补齐缺失的依赖，冲突时显示差异。先用 kubectl 看节点 Ready 和控制器 AVAILABLE，再用 `lab inventory --lab` 查看章节对象（全量清单用 `lab inventory`）。环境检查包含 Webhook 试提交，不保存 Job。

每页按顺序点击命令块，等待状态稳定后再继续。命令报错先停下排查，只重试当前查询。页末点击 **CHECK**。工具字段来源可用 `lab explain quota` 查看。

```
kubectl config current-context
lab plan --full
```{{exec}}

## A · 一键安装

`lab install`{{exec}}

## B · 手动安装

```
lab prepare &&
lab install kwok &&
lab install stages &&
lab install nodes &&
kubectl get nodes -L nvidia.com/gpu.product
```{{exec}}

```
cd /opt/kueue-labs || exit 1
curl -fsSL --retry 2 --retry-all-errors --max-time 45 "https://github.com/kubernetes-sigs/kueue/releases/download/v0.21.1/manifests.yaml" -o manual.yaml &&
lab verify-manifest /opt/kueue-labs/manual.yaml &&
grep '^kind:' manual.yaml | sort | uniq -c &&
mv manual.yaml manifests.yaml
```{{exec}}

```
lab compatible &&
lab install kueue &&
lab check core
```{{exec}}

**Namespace · tenant-a**

`cat /opt/kueue-labs/resources/tenant-a.yaml`{{exec}}

`lab prerequisite tenant-a`{{exec}}

**Namespace · tenant-b**

`cat /opt/kueue-labs/resources/tenant-b.yaml`{{exec}}

`lab prerequisite tenant-b`{{exec}}

**ResourceFlavor · gpu-a100**

`cat /opt/kueue-labs/resources/gpu-a100.yaml`{{exec}}

`lab prerequisite gpu-a100`{{exec}}

**ClusterQueue · tenant-a-cq**

`cat /opt/kueue-labs/resources/team-a-clusterqueue.yaml`{{exec}}

`lab prerequisite team-a-clusterqueue`{{exec}}

**ClusterQueue · tenant-b-cq**

`cat /opt/kueue-labs/resources/team-b-clusterqueue.yaml`{{exec}}

`lab prerequisite team-b-clusterqueue`{{exec}}

**LocalQueue · default**

`cat /opt/kueue-labs/resources/team-a-localqueue.yaml`{{exec}}

`lab prerequisite team-a-localqueue`{{exec}}

**LocalQueue · default**

`cat /opt/kueue-labs/resources/team-b-localqueue.yaml`{{exec}}

`lab prerequisite team-b-localqueue`{{exec}}

## C · 验证

```
kubectl get nodes
kubectl get deploy -n kueue-system
lab inventory --lab
```{{exec}}
