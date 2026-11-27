# 豆包适配层（doubao adapter）v1.1

用途：让豆包工作端能**原样执行** DSH `github-checkpoint-sync` 的检查点协议，不重写协议、不改上游技能。

## 脚本清单

| 脚本 | 角色 | 与上游关系 |
|---|---|---|
| `precheck.ps1` | 提交前门禁（只看**索引**） | **fork**：只新增"文件级白名单"匹配，检查项与 0/2/3 语义逐字保留 |
| `history-scan.ps1` | 推送前门禁（看 `base..HEAD` **历史**） | 新增（本轮 AH-P12-01） |
| `patterns.ps1` | 敏感模式单点定义 | 新增（本轮），与 precheck 内联数组由回归 T1 断言一致 |
| `checkpoint-sync.ps1` | 编排：暂存→门禁→索引提交→历史检查→推送 | 新增编排层，不新增协议状态/字段 |
| `sanitize-for-upload.ps1` | 上传前脱敏 + 残留复核 | 新增，fail-closed（残留命中即 exit 3） |
| `tests/regression-p12.ps1` | 16 用例回归（沙箱内跑） | 新增（本轮） |

## 为什么需要 fork precheck

上游 `precheck.ps1` 的 `-AllowPath` 只支持**目录前缀**，而协作仓库根目录必须提交 `README.md` / `HANDOFF.md` / `.gitignore`；`'README.md'` 会被规范成 `'README.md/'`，精确比较永远不成立 → 根文件必被判越界。

fork 改动（`git diff --no-index` 实测：**38 插入 / 17 删除**，全部落在文件头说明、scope 块、catch 诊断）：

1. 头部加 fork 说明与出处；
2. scope 块改为双重语义：每条都当目录前缀（与上游一致），**不带结尾 `/` 的条目再按精确文件匹配**；
3. `catch` 增加 `PositionMessage` / `ScriptStackTrace`；
4. 文件编码 UTF-8 **BOM**（PS 5.1 读无 BOM 的中文注释会按 ANSI 解码，可能吞掉下一行代码）。

未改动：敏感文件名正则、二进制/压缩包识别、`5 MB` 拦截与 `1 MB` 告警、gitlink 检测、密钥正则、`0/2/3` 退出码、`fail-closed` 行为。**本轮没有给 precheck 加新规则** —— 新规则在 `patterns.ps1`，供 history-scan 复用。

## 关键调用形态（踩过的坑）

- **多值数组参数不要走 `-File`**。`powershell -File precheck.ps1 -AllowPath '.ai/','docs/'` 会静默只取第一个前缀；`New-CompassNote.ps1 -Tags 'a','b'` 会被合并成 `a','b`。都不报错。正确写法：

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "& 'precheck.ps1' -Repo <repo> -AllowPath @('.ai/','docs/','README.md')"
```

`checkpoint-sync.ps1` 内部已按 `-Command` + 数组字面量调用；同时对白名单条目做显式校验（含 `,` / 绝对路径 / `..` → exit 2）。

## 编排脚本的授权模型（v1.1）

```
-Stage      只把白名单命中的文件 git add -- <逐个路径>；越界文件只提示、不碰
            （永不使用 git add -A / -u / commit -a）
-Check      默认行为：校验索引 ⊆ 白名单 → precheck（fail-closed）→
            再次校验索引未变（TOCTOU，变了 exit 5）
-Commit     需 -TaskId；**只提交索引**（git commit 不带 pathspec，不用 --only）；
            提交后核对：提交文件集合 == 被检查集合，且 HEAD:<path> 的 blob hash == 检查时 :<path> 的 hash
-WhatIfOnly 用**临时索引副本**做暂存与检查，结束核对真实索引 SHA256 与 HEAD 未变；不 commit、不 push
-Push       需 -AllowPush + -Remote + -Branch + -AuthorizedRepoUrl 四者齐全；
            1) 校验推送 URL：get-url --push --all 必须恰好 1 个且与授权 URL 归一后逐字相同
            2) 跑 history-scan.ps1 检查 base..HEAD（首次推送=全历史），非 0 即停
            3) push（永不 --force）→ ls-remote 复核 head
```

退出码：`0` OK / `2` ERROR（无法判定：git 失败、基线不明、解析失败）/ `3` BLOCKED（有命中）/ `4` 未授权 / `5` 索引越界或检查后索引被改。

## 已验证（AH-P12-01，16/16 PASS）

- 暂存后改工作区：提交内容干净、工作区改动保留（旧写法 `--only` 会把伪造凭据写进提交，已复现）
- 历史里的"先提交后删除"敏感文件：首次推送与有基线两种场景均 exit 3
- 基线不可解析：exit 2（不当作空结果 PASS）
- 双 push URL / 错 URL：exit 4；正确 URL：exit 0 且裸仓收到提交
- `-WhatIfOnly`：真实索引与 HEAD 不变，预演仍能拦住越界 `.env`
- 原门禁回归：`.env` exit 3 / 越界暂存 exit 5 / 缺 `-AllowPush` exit 4

## 与 AI-Hub 的关系

- 技能主副本：`F:\AI-Hub\skills\shared\github-checkpoint-sync\`（与 DSH 源逐字节一致，勿改）
- 豆包入口：`<doubao>\.user_skills\github-checkpoint-sync\`（字节级复制，可回滚）
- 上游维护建议：本目录 `UPSTREAM_NOTES.md`（只建议，不改 DSH 原件）
- 出处与哈希：本目录 `PROVENANCE.md`
