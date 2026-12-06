# 发布架构

## 权限和数据流

完整 Vault → 本机发布器生成获准快照 → 独立导出仓 → 仅含脱敏内容的私有共享仓 → ChatGPT / Knowledge Atlas 读取。Obsidian Git 使用独立备份仓，连接器只获共享仓读取权限。当前共享分支虽在不同 checkout，备份和共享仍同仓，普通 GitHub repo access 不按分支限制读取。上线前需要独立仓库边界以及读者身份的正、负验收。可先评估保留现有共享仓并迁走备份是否仍会留下旧对象访问风险；若旧仓曾含完整库，应优先用全新共享仓，仅从审核通过的导出快照起步。迁移、访问回收和旧历史处置另行授权。 [GitHub 仓库角色](https://docs.github.com/en/organizations/managing-user-access-to-your-organizations-repositories/repository-roles-for-an-organization)

## 一个本机发布接口

版本化命令支持 publish-note、list-pending、get-status、publish-pending。CLI 接收相对路径、note_kind、source_agent、idempotency_key，可携带已保存修订的 expected_digest。只从本机配置解析 Vault 和仓库，不接受调用方传入仓库、分支或凭据。批量请求提交预览签发的短期快照标识及选中项，发布前复核当前文件修订。非本机端交付 Markdown，由已授权 Windows 客户端接手，后续如需跨机入口再设计受信传输。source_agent 用于追溯，不赋权。

1. 拒绝绝对路径、设备路径、UNC、盘符相对路径、ADS、dot segments、非 Markdown 与非法 Windows 名称。按卷、组件和边界解析，拒绝 junction、symlink、其他 reparse point 及多链接文件。对已打开句柄的最终路径、文件类型和标识复核后读取一次私有快照，再从同一快照提取元数据、计算摘要并导出。路径映射后检查大小写和 Unicode 冲突、保留命名空间。限制可信根的 ACL。
2. 沿用既有目录和拒绝规则。MVP 只接收自写视频笔记和明确可发布的材料。校验 UTF-8、大小、标题、来源、合法标签与真实锚点，支持已有行内标签；有 frontmatter 就解析并验证。无时间定位的材料必须有证据降级说明。仅提取获准字段，标题、标签、摘要、链接先自检再过滤，禁传附件、原字幕和第三方全文。仅本地请求跳过入队，保存位置须是发布器拒绝区。筛除后以稳定原因码告知，不自动改写以通过筛选。
3. 以 Windows 进程锁串行保护作业库和导出仓共享状态；作业库使用本机 SQLite 事务，存顶层状态、逻辑 note_id、精确快照摘要、审计记录及预计提交/目标路径。逻辑 ID 使用本机生成的随机 ID，持久映射笔记身份。rename 需显式迁移映射，碰撞暂停。相同调用 key + 相同快照重用作业；同 key 不同内容返回冲突；跨端不同 key 的同一 note_id 与相同获准字节合并。只暂存目标笔记，禁止钩子或过滤器改写未验证字节；逐次核对 staged 路径及 blob。推送用固定 URL/目标、快进和专用工作区，Git 权限与凭据仅在发布器的系统凭据上下文。
4. 推前记录本地提交、父提交和预期 blob。GitHub 回读先解析共享分支 ref，确认指向本次提交，或远端前进时证明本次提交在其祖先链。随后通过 Contents 固定已观察的 SHA 核对目标路径与 blob，再用 blob API 核对精确字节和期望散列；若远端已前进还须核对当前目标路径，漂移时停止自动确认。HTTP 错误、内容不同或无法证明祖先均保留待核验。GitHub 凭据由发布器从既有系统凭据层获得。 [Contents 接口](https://docs.github.com/en/rest/repos/contents) · [Git blob 接口](https://docs.github.com/en/rest/git/blobs)
5. 推成功但回读前中断时，从本机已记录提交向 GitHub 查询，再推进同一作业。远端未收到且仍从预计父提交出发时快进重推同一提交。非快进、意外提交和内容冲突挂起，重复触发只返回相同作业，按有上限的退避重试可恢复的故障。周期发现与即时路径共用该锁、队列和核验器；周期任务只做漏项和重试兜底。

| 作业状态 | 状态回执与用户显示 |
| --- | --- |
| GENERATED / LOCAL_SAVED / ELIGIBLE | 生成、写入及内部发布检查分别留证。仅本地跳过发布。 |
| LOCAL_SAVED_REMOTE_PENDING | 本地已写；排队、网络或锁繁忙等原因分类。 |
| PUSHED_AWAITING_VERIFY | 获推送确认或恢复时观察到远端提交；字节尚未完成核验。 |
| VERIFIED_INDEX_PENDING | 笔记已远端核验，索引正在补发。 |
| PUBLISHED | 笔记与发现索引均完成远端回读。 |
| REJECTED / NEEDS_REVIEW | 政策拒绝或冲突，显示原因并保留原稿，由用户决定后续。 |

回执包含 schema_version、job_id、status、vault_relative_path、remote_relative_path、note_commit_sha、note_blob_sha、source_agent、UTC 时间和 reason_code。不可知的 SHA 留空。插件内的路径本机可见，回执不输出凭据、绝对路径或原始报错。对用户回报相对远端路径和固定笔记 SHA，索引延迟单独显示。

## 增量索引与发现

固定候选入口 discovery/index-v1.json。小规模以单份确定性排序 JSON 起步，达到容量或读取限制再分片。服务端通过 note_id 更新单条记录，不扫描 Vault，就地生成已核验记录的当前视图。最小字段为 schema_version、note_id、发布相对路径、脱敏标题、note_type、获准 tags、首次发布时间、笔记更新时间（获准才提供）、verified_at、可选的短自写摘要、note_commit_sha、note_blob_sha 和 status=verified。摘要缺失则省略，索引只出现通过同等隐私检查的字段。删除、改名与撤回需要显式更新当前发现视图；Git 已有历史按专项流程处理。

事务顺序为笔记提交 A → GitHub 证明 A 与 blob → 本机写 VERIFIED_INDEX_PENDING → 索引提交 B 引用 A → 远端确认 B 与索引 blob → 完成。B 不引用自身，校验或推送中断后仅重试相应阶段。索引校验还核对各受影响路径当前仍映射预期 blob；远端漂移冲突需人工处理。账本也保留 A 已发布、B 待补的记录。首次启动索引从下一条已验证笔记开始，历史回填可另行对远端候选做限定批次校验。

ChatGPT 有需求时解析共享分支 HEAD 一次并固定索引版本，按类型、标签、时间选记录；再根据记录的 note_commit_sha 取相对路径并核对 blob，注明固定提交和路径。索引不可用时沿用已验证的同 HEAD 树和固定路径契约，并说明覆盖范围。连接器权限或 404 与文件不存在分别报告。Git push 不刷新聊天上下文，无外部推送通知。Atlas 以后消费同一 schema 和固定引用，只做派生视图。

## Obsidian 桌面交互

Ribbon 和命令面板进入“发布待处理 AI 笔记”。可选“将当前笔记发布到 AI-Hub”，保存与状态一致后再请求预检。列表列出可发布、等待验证以及拒绝原因；可选择范围，展示脱敏后目标路径并由用户确认。列表变化时重新预览。状态栏显示上次完整成功时间、待处理数以及最近结果，点开即见重试项。伴侣只通过本机固定 CLI 请求状态，Git 和权限处理留在发布器。

独立意见与已发送的评审问题见 [UPSTREAM-DISCUSSION.md](UPSTREAM-DISCUSSION.md)。当前建议在证明隔离前保留设计和沙箱，完成发布器核验后再接 UI。
