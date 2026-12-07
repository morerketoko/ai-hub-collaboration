# AI-Hub 任务交付核验

在仓库根目录运行。需要 Git 和 PowerShell。工具通过现有 `taskctl remote` 读取 `origin` 上的任务分支，再用 Git 检查指定完整提交是否仍在该分支的历史中。它读取固定提交里的任务单和回执，核对交付提交、回执提交、文件内容及提交顺序。它只读取 Git 和远端，不执行回执里的内容。

```powershell
$id = 'AH-RELAY-20261207-01'
git fetch --no-tags origin "refs/heads/task/$id"
$fixed = '<SUBMITTED 检查点的完整 SHA>'
& ".ai/tasks/$id/relay-verify.ps1" -TaskId $id -FixedSha $fixed
```

`-FixedSha` 取自远端回读的提交。该提交的 `TASK.md` 应为 `SUBMITTED`、`REVIEWING` 或 `ACCEPTED`，并绑定本轮交付和回执。退出码 0 返回 `ok: true` 和三个固定 SHA。退出码 1 返回 `ok: false` 和错误码。若远端分支头更新后本地还没有该提交（`E_REMOTE_COMMIT`），先刷新任务分支对象再运行。核验结果可作为上游独立验收的输入。

## 测试

```powershell
$beforeReceipt = '<本轮回执写入前的完整 SHA，例如成果提交>'
& ".ai/tasks/$id/relay-verify.tests.ps1" -MissingReceiptSha $beforeReceipt -FixedSha $fixed
```

检查错误 SHA、缺回执、正常提交和重复读。重复读比较整行 JSON。省略 `-FixedSha` 可在提交回执前运行两项负例。测试使用已存在的分支快照。
