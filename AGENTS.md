# 开发约定

- 源码在 lessons、resources、templates、scripts。dist 是可再生发布产物，禁止手改。每章须从全新双节点环境独立启动。
- 后台只准备工具并检查环境。部署必须由学员触发。安装前展示清单，两种安装方式共用固定版本和同一套验收。不得把教学目标提前放进 deps。
- 中英文保持同义，专业字段保留原文。每步说明原理、命令、预期现象与排障。操作写入编号 Bash 文件，引用的 YAML 由构建器嵌入。不要在命令中依赖上一页的工作目录或变量。
- 新增步骤须在 scripts/check.sh 按章节及步骤增加只读断言。匹配 UID、Conditions、数量和实际节点。禁止通过修改资源、忽略错误或固定等待时间使验证通过。
- 每次执行 make test。变更控制器版本时重新校验官方清单摘要、CRD 和镜像，验证手动与自动安装、重复运行和错误路径。真实测试只在隔离临时集群运行，禁止指向开发机默认集群。
- 提交前核对 CI 章节矩阵、命令格式、双语布局及平台入口。区分离线、Kind 和 Killercoda 结果。不得提交凭据、集群配置、临时日志或过程文档。
- course.json 中的 observe 只标记纯观察步骤，步骤编号从 1 开始。每步须提供双语 body、expected、why 和 hints。跨步骤证明同一 Job 恢复时，在操作中用 lab remember 记录 UID，验收时用 same 比较。
- 一页解决一个业务问题。先用 kubectl 取证，解释配置、字段、预期和异常。查询类 lab 只作可选捷径，工具说明与 lab explain 共用 templates/tools.json。终端只显示英文。
- 编号脚本中每个 # @section-id 区块独立执行。双语 sections 按页和同序 ID 配置 title、before、after。inline 指定首次 apply 前展示的完整 YAML。页面正文不重复执行 lab check，校验由 CHECK 触发。
- 同页瞬时状态要在操作里用 lab capture 记录，由 check 的命名分支检查状态并输出身份，页末用 evidence 核对。纯查询步骤只检查现场。production 写本章独立排障方法。
