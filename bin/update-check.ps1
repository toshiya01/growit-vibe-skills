# Growit Vibe Skills 새 버전 확인 (Windows PowerShell). 맥·리눅스의 bin/update-check와 같은 동작.
# 스킬이 시작할 때 부른다(설치 시 ~/.growit-vibe/update-check.ps1 로 연결됨).
#   update-check.ps1           출력: UPGRADE_AVAILABLE <지금> <새 버전> / JUST_UPGRADED <이전> <지금> / (없음). 출력 끝에 "[AI 안내]" 줄이 붙는다
#   update-check.ps1 --force   기다리는 시간 없이 지금 확인(최신이면 UP_TO_DATE <지금>)
#   update-check.ps1 --update  지금 업데이트 / --snooze 24시간 뒤 / --auto 앞으로 자동 / --off·--on 확인 끄기·켜기
$Force = $false; $Opt = ""; if ($args.Count -gt 0) { $Opt = "$($args[0])" }  # param을 쓰면 "--off"를 PowerShell 옵션으로 착각한다
try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch {}
$Root = Split-Path $PSScriptRoot -Parent
$State = $env:GROWIT_VIBE_STATE; if (-not $State) { $State = Join-Path $HOME ".growit-vibe" }
New-Item -ItemType Directory -Force $State | Out-Null
$Conf = Join-Path $State "config"; $Cache = Join-Path $State "last-check"; $Snooze = Join-Path $State "snoozed"
$TTL = 21600  # 6시간 (미루기는 따로 24시간)

function Now { [DateTimeOffset]::UtcNow.ToUnixTimeSeconds() }
function Get-Conf([string]$k) {
  if (-not (Test-Path $Conf)) { return "" }
  $v = Get-Content $Conf | Where-Object { $_ -like "$k=*" } | Select-Object -Last 1
  if ($v) { return $v.Substring($k.Length + 1) } else { return "" }
}
function Set-Conf([string]$k, [string]$v) {
  $lines = @(); if (Test-Path $Conf) { $lines = @(Get-Content $Conf | Where-Object { $_ -notlike "$k=*" }) }
  Set-Content -Path $Conf -Value (@($lines) + "$k=$v")
}
function Get-LocalVer { $f = Join-Path $Root "VERSION"; if (Test-Path $f) { (Get-Content $f -Raw).Trim() } else { "" } }
function Get-RemoteVer {
  if (-not (Test-Path (Join-Path $Root ".git"))) { return $null }
  $env:GIT_TERMINAL_PROMPT = "0"
  git -c http.lowSpeedLimit=1000 -c http.lowSpeedTime=10 -C $Root fetch -q origin main 2>$null | Out-Null
  if ($LASTEXITCODE -ne 0) { return $null }
  $v = git -C $Root show origin/main:VERSION 2>$null
  if ($LASTEXITCODE -ne 0) { return $null }
  return "$v".Trim()
}
# AI가 읽는 안내. 어느 스킬에서 불러도 같은 방식으로 처리하게 출력에 함께 싣는다.
$Me = 'powershell -ExecutionPolicy Bypass -File ~/.growit-vibe/update-check.ps1'
function Hint-Ask([string]$v) { "[AI 안내] 사용자에게 한 번만 묻는다: `"Growit 스킬 새 버전(v$v)이 있어요.`" ① 지금 업데이트 (추천, 1분 이내) → $Me --update 실행 ② 하루 뒤에 다시 묻기 → --snooze 실행 ③ 앞으로는 묻지 말고 자동으로 → --auto 실행 뒤 --update 실행. 답을 처리한 뒤 사용자가 원래 하려던 일로 바로 이어간다." }
function Hint-Done([string]$a, [string]$b) { "[AI 안내] `"v$a → v${b}으로 업데이트했어요`"와 위 바뀐 내용 3줄 이내를 쉬운 말로 알리고 `"새 버전은 도구를 다시 시작하면 적용돼요`"를 덧붙인 뒤, 사용자가 원래 하려던 일로 바로 이어간다." }
function Hint-Fail { "[AI 안내] `"업데이트에 실패했어요. 지금 버전으로 계속할게요`"라고 알리고 원래 하려던 일을 진행한다." }
function Test-Newer([string]$a, [string]$b) { try { return ([version]$b) -gt ([version]$a) } catch { return $false } }

function Invoke-Update {  # 결과 줄을 출력하고 $script:Rc에 성공(0)/실패(1)를 남긴다
  $script:Rc = 0
  $old = Get-LocalVer
  $log = Join-Path $State "last-update.log"
  $ps = (Get-Process -Id $PID).Path  # 지금 쓰는 PowerShell 그대로
  & $ps -NoProfile -ExecutionPolicy Bypass -File (Join-Path $Root "install.ps1") update *> $log
  if ($LASTEXITCODE -ne 0) { "UPDATE_FAILED $old"; Get-Content $log -Tail 3; Hint-Fail; $script:Rc = 1; return }
  $new = Get-LocalVer
  Remove-Item -Force -ErrorAction SilentlyContinue $Cache, $Snooze
  "JUST_UPGRADED $old $new"
  $cl = Join-Path $Root "CHANGELOG.md"  # 쉬운 말 변경 기록에서 이전 버전 이후 항목만
  if (Test-Path $cl) {
    $on = $false; $n = 0
    foreach ($l in Get-Content $cl -Encoding UTF8) {
      if ($l -like "## v*") { if ($l -like "## v$old *") { break }; $on = $true; continue }
      if ($on -and $l -like "- *" -and $n -lt 10) { $l; $n++ }
    }
  }
  Hint-Done $old $new
}

function Ensure-Hook {  # 지금 폴더가 PLAN.md 있는 git 프로젝트인데 "저장 전 검사"가 없으면 넣는다(예전에 만든 프로젝트용). 남의 훅은 건드리지 않는다
  try {
    if (Test-Path (Join-Path $State "no-rules")) { return }
    $src = Join-Path (Join-Path $Root "hooks") "pre-commit"; if (-not (Test-Path $src)) { return }
    $top = "$(git rev-parse --show-toplevel 2>$null)".Trim()
    if ($LASTEXITCODE -ne 0 -or -not $top -or -not (Test-Path (Join-Path $top "PLAN.md"))) { return }
    if ("$(git config core.hooksPath)".Trim()) { return }
    $h = "$(git rev-parse --git-path hooks/pre-commit 2>$null)".Trim(); if (-not $h) { return }
    if (-not [IO.Path]::IsPathRooted($h)) { $h = Join-Path (Get-Location).Path $h }
    $new = [IO.File]::ReadAllText($src) -replace "`r`n", "`n"
    if (Test-Path $h) { $old = [IO.File]::ReadAllText($h); if ($old -notmatch 'growit-vibe pre-commit' -or $old -eq $new) { return } }
    New-Item -ItemType Directory -Force (Split-Path $h -Parent) | Out-Null
    [IO.File]::WriteAllText($h, $new, (New-Object Text.UTF8Encoding $false))
    if ($PSVersionTable.PSEdition -eq "Core" -and -not $IsWindows) { chmod +x $h }
  } catch {}
}

switch ($Opt) {
  "--update" { Invoke-Update; exit $script:Rc }
  "--snooze" { $rv = ""; if (Test-Path $Cache) { $rv = ((Get-Content $Cache -Raw).Trim() -split ' ')[2] }; Set-Content $Snooze "$rv $(Now)"; exit 0 }
  "--auto" { Set-Conf "auto_update" "true"; exit 0 }
  "--off" { Set-Conf "update_check" "off"; exit 0 }
  "--on" { Set-Conf "update_check" "on"; Remove-Item -Force -ErrorAction SilentlyContinue $Cache; exit 0 }
  "--force" { Remove-Item -Force -ErrorAction SilentlyContinue $Cache, $Snooze; $Force = $true }
  "" { }
  default { Get-Content $PSCommandPath -TotalCount 4 | ForEach-Object { $_ -replace '^# ?', '' }; exit 1 }
}

Ensure-Hook
if ((Get-Conf "update_check") -eq "off") { exit 0 }
$Local = Get-LocalVer; if (-not $Local) { exit 0 }

# 최근에 확인했으면 저장해 둔 결과를 쓴다: "<시각> <지금 버전> <원격 버전>"
$Remote = ""
if (Test-Path $Cache) {
  $c = (Get-Content $Cache -Raw).Trim() -split ' '
  if ($c.Count -ge 3 -and ((Now) - [long]$c[0]) -lt $TTL -and $c[1] -eq $Local) { $Remote = $c[2] }
}
if (-not $Remote) {
  $Remote = Get-RemoteVer
  if (-not $Remote) { exit 0 }  # 인터넷·로그인 문제면 조용히 넘어간다(다음에 다시 확인)
  Set-Content $Cache "$(Now) $Local $Remote"
}

if (-not (Test-Newer $Local $Remote)) { if ($Force) { "UP_TO_DATE $Local" }; exit 0 }
if ((Get-Conf "auto_update") -eq "true") { Invoke-Update; exit 0 }
if (Test-Path $Snooze) {
  $s = (Get-Content $Snooze -Raw).Trim() -split ' '
  if ($s.Count -ge 2 -and $s[0] -eq $Remote -and ((Now) - [long]$s[1]) -lt 86400) { exit 0 }
}
"UPGRADE_AVAILABLE $Local $Remote"
Hint-Ask $Remote
exit 0
