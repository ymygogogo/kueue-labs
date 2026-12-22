# 开发约定

- 源码在 lessons、resources、templates、scripts。dist 是可再生发布产物，禁止手改。每章须从全新双节点环境独立启动。
- 后台只准备工具并检查环境。部署必须由学员触发。安装前展示清单，两种安装方式共用固定版本和同一套验收。不得把教学目标提前放进 deps。
- 中英文保持同义，专业字段保留原文。每步说明原理、命令、预期现象与排障。操作写入编号 Bash 文件，引用的 YAML 由构建器嵌入。不要在命令中依赖上一页的工作目录或变量。
- 新增步骤须在 scripts/check.sh 按章节及步骤增加只读断言。匹配 UID、Conditions、数量和实际节点。禁止通过修改资源、忽略错误或固定等待时间使验证通过。
- 每次执行 make test。变更控制器版本时重新校验官方清单摘要、CRD 和镜像，验证手动与自动安装、重复运行和错误路径。真实测试只在隔离临时集群运行，禁止指向开发机默认集群。
- 提交前核对 CI 章节矩阵、命令格式、双语布局及平台入口。区分离线、Kind 和 Killercoda 结果。不得提交凭据、集群配置、临时日志或过程文档。
- course.json 中的 observe 只标记纯观察步骤，步骤编号从 1 开始。每步须提供双语 body、expected、why 和 hints。跨步骤证明同一 Job 恢复时，在操作中用 lab remember 记录 UID，验收时用 same 比较。
- 每章首次引入查询工具时先执行原生 kubectl，解释字段、输出和计算口径，再用 lab 对照。重复使用保留简短提示。tools.json 与 lab explain 共用说明，终端包只带英文。
- 编号脚本用 # @before、# @action、# @native、# @compare、# @advanced、# @verify 分块。native 与 verify 必填。较长的原生观察可在 native 前用 # @route、# @request、# @budget、# @decision 分隔，变量与使用处须同块。每块单独执行，校验命令放在末尾。production 写本章独立排障方法。
