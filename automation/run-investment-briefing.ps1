# Daily investment briefing - unattended headless run (called by Windows Task Scheduler at 08:07)
# Spawns a headless Claude with a NARROW tool whitelist (git / web / read-write / subagent only).
$ErrorActionPreference = "Continue"
$proj = "<你的仓库本地绝对路径>"
Set-Location $proj
$logDir = Join-Path $proj "Project\assistants\automation\logs"
if (!(Test-Path $logDir)) { New-Item -ItemType Directory -Force $logDir | Out-Null }
$ts  = Get-Date -Format "yyyy-MM-dd_HHmmss"
$log = Join-Path $logDir "briefing_$ts.log"
# Read the Chinese slash command from a UTF-8 file so this .ps1 stays pure-ASCII (no BOM headaches)
$prompt = Get-Content -Raw -Encoding UTF8 (Join-Path $proj "Project\assistants\automation\prompt.txt")
"=== start $ts ===" | Out-File -FilePath $log -Encoding utf8
# Empty stdin avoids the 3s "no stdin" wait. NARROW whitelist: Bash limited to git only
# (the task only ever shells out to git); everything else is web/read-write/subagent.
# stdout(briefing text) -> log as clean UTF-8; stderr -> separate .err file (keeps log readable).
$null | claude -p $prompt --allowedTools "Bash(git *) WebSearch WebFetch Read Write Edit Glob Grep Task" 2>> "$log.err" | Out-File -FilePath $log -Append -Encoding utf8
"=== exit $LASTEXITCODE end $(Get-Date -Format HH:mm:ss) ===" | Out-File -FilePath $log -Append -Encoding utf8
