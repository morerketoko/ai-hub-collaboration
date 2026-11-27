# 豆包适配层（doubao adapter）

用途：让豆包工作端能**原样执行** DSH `github-checkpoint-sync` 的检查点协议，不重写协议、不改上游技能。

## 三个脚本

| 脚本 | 角色 | 与上游关系 |
|---|---|---|
| `precheck.ps1` | 提交前门禁 | **fork**：只新增"文件级白名单"一种匹配，其余检查逐字保留 |
| `checkpoint-sync.ps1` | 编排：暂存→门禁→提交→推送 | 新增编排层，不新增协议状态/字段 |
| `sanitize-for-upload.ps1` | 上传前脱敏 + 残留复核 | 新增，fail-closed（残留命中即 exit 3） |

## 为什么需要 fork

上游 `precheck.ps1` 的 `-AllowPath` 只支持**目录前缀**：

```
$scope = $AllowPath | %{ ($_ -replace '\\','/').TrimEnd('/') + '/' }
$norm.StartsWith($s)
```

协作仓库根目录必须提交 `README.md` / `HANDOFF.md` / `.gitignore`，而 `'README.md'` 会被规范成 `'README.md/'`，精确比较永远不成立 → 根文件必被判越界。

fork 的改动（`git diff --no-index` 实测：36 插入 / 16 删除，全部落在文件头说明、scope 块、catch 诊断）：

1. 头部加 fork 说明与出处；
2. scope 块改为双重语义：**每条都当目录前缀**（与上游一致），**不带结尾 `/` 的条目再按精确文件匹配**；
3. `catch` 增加 `PositionMessage` / `ScriptStackTrace`（原版只打消息，出错时定位不到行）；
4. 文件编码转 UTF-8 **BOM**（PS 5.1 读无 BOM 的中文注释会按 ANSI 解码，可能吞掉下一行代码）。

未改动：敏感文件名正则、二进制/压缩包识别、`5 MB` 拦截与 `1 MB` 告警、gitlink 检测、密钥正则、`0/2/3` 退出码语义、`fail-closed` 行为。

## 关键调用形态（踩过的坑）

- **多值 `-AllowPath` 不要走 `-File`**。`powershell.exe -File precheck.ps1 -AllowPath '.ai/','docs/'` 会静默只取第一个前缀（不报错）。正确写法：

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "& 'precheck.ps1' -Repo <repo> -AllowPath @('.ai/','docs/','README.md')"
```

`checkpoint-sync.ps1` 内部已按 `-Command` + 数组字面量调用，无需调用方关心。

## 编排脚本的授权模型

```
-Stage     只把白名单命中的文件 git add -- <逐个路径>；越界文件只提示、不碰
            （永不使用 git add -A / -u / commit -a）
-Check     默认行为：校验索引 ⊆ 白名单，再跑 precheck；非 0 一律停
-Commit    需 -TaskId；提交信息 checkpoint(<task-id>): <msg>
-Push      需 -AllowPush + -Remote + -Branch + -AuthorizedRepoUrl 四者齐全，
           且远端 URL 与授权 URL 逐字相同，推送后 ls-remote 复核 head
```

退出码：`0` OK / `2` ERROR / `3` precheck BLOCKED / `4` 未授权 / `5` 索引越界。

## 与 AI-Hub 的关系

- 技能主副本：`F:\AI-Hub\skills\shared\github-checkpoint-sync\`（与 DSH 源逐字节一致，勿改）
- 豆包入口：`<doubao>\.user_skills\github-checkpoint-sync\`（字节级复制，可回滚）
- 出处与哈希：本目录 `PROVENANCE.md`
