# Kueue Hands-on Labs

在 Killercoda 双节点 kubeadm 集群中学习 AI 训练任务的排队与准入。每章独立，约 15～25 分钟，使用 CPU requests 模拟算力预算。没有真实 GPU、显存或设备插件。默认英文。在介绍页点「中文」打开同章中文版。请在启动前选择语言，两个版本使用独立实验环境。终端统一使用英文。

Learn Kueue on a two-node Killercoda cluster. Each standalone lesson uses CPU requests to model training quotas. Choose English or 中文 on the introduction page before starting. Each language opens a separate scenario. Terminal messages remain in English. Select guided or manual installation in every lesson.

[在线课程 · Killercoda](https://killercoda.com/ymygogogo)

| 课程 | 在线实验 | 动手验证 |
|---|---|---|
| 01 Introduction | [English](https://killercoda.com/ymygogogo/scenario/01-introduction) · [中文](https://killercoda.com/ymygogogo/scenario/01-introduction-zh) | 认识 Controller、Webhook、CRD，创建首个 Flavor |
| 02 ResourceFlavor | [English](https://killercoda.com/ymygogogo/scenario/02-resource-flavor) · [中文](https://killercoda.com/ymygogogo/scenario/02-resource-flavor-zh) | 模拟 A100 标签漂移，观察已准入但无法调度的 Pod |
| 03 ClusterQueue | [English](https://killercoda.com/ymygogogo/scenario/03-cluster-queue) · [中文](https://killercoda.com/ymygogogo/scenario/03-cluster-queue-zh) | 500m 池排队两个 300m 请求，扩到 800m 后核对 600m |
| 04 LocalQueue | [English](https://killercoda.com/ymygogogo/scenario/04-local-queue) · [中文](https://killercoda.com/ymygogogo/scenario/04-local-queue-zh) | 两个租户的同名队列，错误标签与恢复 |
| 05 Job & Workload | [English](https://killercoda.com/ymygogogo/scenario/05-workload) · [中文](https://killercoda.com/ymygogogo/scenario/05-workload-zh) | 追踪 UID、配额预留、准入、运行、正常退出及配额释放 |

后续 06～12 规划配额释放、Cohort、借贷限制、优先级、FIFO、抢占与 Fair Sharing。13～18 规划成组准入、AdmissionCheck、TAS、MultiKueue、指标与排障。单 Worker 可演示标签和单域约束，跨机架对照需多节点。真实 MultiKueue 需独立 API Server，优先评估多集群 Kind。在线资源不足时标明仅为配置分析。

## 学员操作 / Getting started

只在新建的临时实验环境运行。后台在 `/opt/kueue-labs` 准备 CLI、清单及章节资源，记录初始对象名。不会自动部署 Kueue。课程运行需要 Bash、kubectl、jq、curl、flock、tar、base64 和 sha256sum。

1. `lab plan --full` 下载并核验官方清单，对照集群列出缺失对象。该操作不写入 Kubernetes。
2. 选择 `lab install` 或跟随页面逐步下载、检查、应用清单。手动安装一半可切换到一键安装。也可分别运行 `lab install kueue` 和 `lab install deps`。遇到版本冲突先检查 `lab version`，不要覆盖其他环境。
3. `lab inventory --system` 查看系统对象，`--crds` 查看 CRD，`--lab` 查看章节依赖和租户任务，`--json` 输出结构化结果。来源按清单、队列标签和 OwnerReference 分类，不能证明操作人身份。`lab status` 查看配额与健康，`lab inspect controller|config|crds|webhook|queues` 每次选一个子命令。
4. 点击 CHECK 或运行 `lab check environment`。练习按顺序执行，使用 `lab check 1`、`lab hint 1` 诊断第一步。观察类步骤检查可观察的集群状态，无法判断学员是否阅读过输出。不要提前执行下一步改变状态。
5. 不同语言版本之间不共享实验进度。安装失败查看 `lab logs` 或 `/var/log/kueue-labs/install.log`，修复后 `lab retry` 重跑最近一次一键安装。手动命令出错请在终端核对错误并重跑该步骤。

## 构建与测试

Linux、Bash 5、GNU tar、Make、jq、Mike Farah yq v4、ShellCheck。构建无需连接当前集群。

```bash
make test
make build LAB=02
make new ID=06 SLUG=resource-quota
```

- `make build` 将每章生成英文原路径和中文 `-zh` 两套 Scenario，共用命令、YAML 和检查逻辑，输出至 `dist/`。
- `make test` 包含生成物校验和离线替身测试。本地缺少 ShellCheck 时明确跳过，CI 必须通过。新增课程后补齐两种语言、练习命令、验证分支和 CI 矩阵。
- 发布构建用 `scripts/release.sh` 从 GitHub Releases API 读取指定版本的资产 SHA-256，核对下载后嵌入包中。离线开发包在实验启动后首次取清单时向 GitHub 查询摘要，限流或摘要缺失会阻止安装。版本见 `templates/version`。更新版本前清除旧的 `templates/sha256` 并重新核验。
- 真实集成测试仅在 GitHub 托管的临时 Linux runner 内运行，使用专用 KUBECONFIG 和双节点 Kind。每章分别走手动和一键安装，再重复安装并运行课程脚本与 CHECK。该测试需要 Docker 和网络，使用 Actions 的 Run workflow 可只做测试。Kind 无法验收平台渲染。

## 发布 / Publishing

1. 在 GitHub 创建仓库并推送源码至 `main`，允许 Actions 写入发布分支。工作流先校验并保存同一份产物，10 组 Kind 测试全部通过后将产物目录内容提交到 `killercoda` 分支。保留历史，禁止强推。
2. 按 [Creator Get Started](https://killercoda.com/creators/get-started) 在 Creator Repository 填写仓库全名及 `killercoda` 分支。将平台给出的 Payload URL 和 Secret 填入 GitHub Settings → Webhooks，选择 `application/json`、Push、Active。Secret 只存于平台设置。
3. 下次成功发布后核对 Webhook Delivery、Creator 同步记录及课程地址。逐章在新环境验证安装前无 Kueue、两种安装方式、语言跳转和命令点击、CHECK 失败及成功、日志与耗时。
4. 需要回退时在 main 回退对应改动，经同一 CI 再发布并复核平台同步。

[Creator 文档](https://killercoda.com/creators) · [Scenario 示例](https://github.com/killercoda/scenario-examples) · [Kueue 安装](https://kueue.sigs.k8s.io/docs/getting-started/installation/) · [Quick Start](https://kueue.sigs.k8s.io/v0.21/docs/getting-started/quick-start/)
