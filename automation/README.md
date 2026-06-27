# 投资简报 · 无人值守自动化（Windows 任务计划程序）

每天 **08:07** 本地自动跑 `/投资简报`（headless Claude，收窄工具白名单）→ 出稿落盘 `outbox/投资简报-YYYY-MM-DD.md` → `git push`。
云端 JVS Claw 09:00 晨报任务再 `git pull` 读这份简报，推到手机。

## 文件
- `run-investment-briefing.ps1` — 包装脚本：cd 项目 → 空 stdin 调 `claude -p`（白名单 `Bash(git *) WebSearch WebFetch Read Write Edit Glob Grep Task`——Bash 只放 git，其余 shell 仍拦）→ 全程写 `logs/`。
- `prompt.txt` — 要跑的命令（`/投资简报`），单独存 UTF-8 供脚本读，让 .ps1 保持纯 ASCII。
- `logs/` — 每次运行一份日志（已 gitignore，不进仓库）。

## 一次性注册（请你亲手在 PowerShell 跑这一段）
> 注册"开机自启的计划任务"是系统级更改，按设计由你本人执行。

```powershell
$dir = "<你的仓库本地绝对路径>\Project\assistants\automation"
$action  = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-NoProfile -ExecutionPolicy Bypass -File `"$dir\run-investment-briefing.ps1`""
$trigger = New-ScheduledTaskTrigger -Daily -At 8:07AM
Register-ScheduledTask -TaskName "SecretaryInvestmentBriefing" -Action $action -Trigger $trigger -Description "每日08:07自动出投资简报并push" -Force
```

## 可靠性设置（错过补跑 + 电池）— 2026-06-24 已应用
注册后再跑这一段，让"关机错过→开机补跑"、"笔记本电池也跑/不中途被杀"生效：
```powershell
$t = Get-ScheduledTask -TaskName "SecretaryInvestmentBriefing"
$t.Settings.StartWhenAvailable        = $true   # 错过(关机/未登录)→开机后尽快补跑
$t.Settings.DisallowStartIfOnBatteries = $false  # 电池供电也跑
$t.Settings.StopIfGoingOnBatteries     = $false  # 跑途中切电池不杀进程
Set-ScheduledTask -TaskName "SecretaryInvestmentBriefing" -Settings $t.Settings
```

## 管理命令
```powershell
# 立即手动跑一次（端到端验证：看它真出稿+push）
Start-ScheduledTask -TaskName "SecretaryInvestmentBriefing"

# 看下次运行时间/状态
Get-ScheduledTask -TaskName "SecretaryInvestmentBriefing" | Get-ScheduledTaskInfo

# 暂停 / 恢复
Disable-ScheduledTask -TaskName "SecretaryInvestmentBriefing"
Enable-ScheduledTask  -TaskName "SecretaryInvestmentBriefing"

# 删除
Unregister-ScheduledTask -TaskName "SecretaryInvestmentBriefing" -Confirm:$false

# 看最近一次日志
Get-Content (Get-ChildItem "$dir\logs\*.log" | Sort-Object LastWriteTime | Select-Object -Last 1) -Tail 40
```

## 限制与安全
- **需登录态运行 + 错过自动补跑**：以"当前用户登录时运行"，凭证才能读到（git push、Claude 订阅认证）。已开 `StartWhenAvailable`——8:07 若关机/未登录，**开机登录后会尽快自动补跑**（约 10 分钟内）；电池供电也跑、跑途中切电池不再杀进程。纯关机当时不跑、靠补跑兜底。
- **0xC000013A（CTRL/控制信号终止）排查**：表现为日志只有 `=== start ===`、`.err` 为空、`LastTaskResult=3221225786`，即 claude 刚启动就被外部杀。常见诱因：睡眠 / 切电池 / 会话中断。已通过上面"电池不杀进程"缓解；若仍复发，查当时是否手动锁屏/睡眠。
- **收窄白名单**：后台 Claude 只被授权这几类工具自动执行，未授权工具仍会被拒；不是全量 bypass。
- **幂等**：当天简报已存在则跳过出稿、不重复 push。
