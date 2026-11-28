# AH-P13-A 增量兼容提案

本轮未修改共享主脚本。以下为后续获准迁移后所需的最小差异。

## 1. taskctl 与 checkpoint

现状已支持 `executor=codex`，真实 `claim`、`start`、推送与回读均通过；本轮建议 **不改** 共享脚本。

## 2. Sync-Skills 的 Codex 目标

当前 Codex 目标硬编码默认用户目录。迁移通过后，建议只把目标解析改为：

```powershell
$codexHome = if ($env:CODEX_HOME) { $env:CODEX_HOME } else { Join-Path $env:USERPROFILE '.codex' }
$targets.codex = Join-Path $codexHome 'skills'
```

必须先跑 `-Check` 与 dry-run，仍保持“只增不改、同名跳过”。本轮不执行 `-Apply`。

## 3. Registry 源路径

`_registry.json` 中 Codex 的 `src` 仍指向旧默认 Home。正式迁移完成后，只更新经核对的 Codex 来源项，不做全文件字符串替换。

## 4. 通用 Agents Skills

当前宿主未提供通用 Agents 目录的原生重定位变量。候选顺序：

1. 若后续宿主版本提供原生目录配置，优先使用。
2. 将同名同内容项去重，迁移独有项到 Codex 原生 Skills 根。
3. 同名不同内容仅保留现有版本并归档另一版本，等待上游裁定，不覆盖。
4. 目录联接需单独批准，且必须先保留原目录。

## 5. Skills 漂移

`video-note-exporter` 在 Codex 源与 Hub 主副本间存在 SHA256 差异。建议上游指定唯一真源后再更新 Registry；本轮不覆盖任一副本。
