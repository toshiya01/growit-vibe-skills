# Growit Vibe Skills 설치·업데이트 (Windows PowerShell)
#   powershell -ExecutionPolicy Bypass -File install.ps1 <claude|codex|antigravity|grok|hermes|all> [-Project]
#   powershell -ExecutionPolicy Bypass -File install.ps1 update [-Project]    최신 버전 받기 + 설치된 곳 모두 다시 설치
#   powershell -ExecutionPolicy Bypass -File install.ps1 version [-Project]   저장소 버전과 설치된 버전 비교
# -Project: 현재 폴더(프로젝트)에만 설치. 없으면 내 컴퓨터 전체(전역)에 설치.
# -NoRules: AI 규칙 파일에 "새 앱은 질문부터" 규칙을 넣지 않는다(이미 넣었으면 뺀다). 다시 넣으려면 -Rules.
#   전역 설치 때 claude는 ~/.claude/CLAUDE.md, codex는 ~/.codex/AGENTS.md 끝에 몇 줄을 넣는다(원래 내용은 그대로, 처음 한 번 백업).
#   전역 설치는 git 설정(init.templateDir)도 바꿔, 새로 만드는 저장소에 "저장 전 검사"를 넣는다(PLAN.md가 있는 프로젝트에서만 동작).
#   -NoRules는 이것도 같이 끈다. 이미 다른 templateDir을 쓰고 있으면 건드리지 않는다.
# 맥·리눅스는 install.sh를 쓴다(같은 동작). 링크 설치(--link)는 Windows에서 지원하지 않는다.
# 인자는 직접 읽는다(param을 쓰면 PowerShell이 "--version" 같은 말을 자기 옵션으로 착각한다)
$Cmd = ""; $Project = $false; $Rules = ""; $RulesOnly = $false
foreach ($a in $args) {
  if ("$a" -in "-Project", "--project") { $Project = $true }
  elseif ("$a" -in "-NoRules", "--no-rules") { $Rules = "off" }
  elseif ("$a" -in "-Rules", "--rules") { $Rules = "on" }
  elseif ("$a" -in "-RulesOnly", "--rules-only") { $RulesOnly = $true }
  else { $Cmd = "$a" }
}
$ErrorActionPreference = "Stop"
try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch {}
$Root = $PSScriptRoot; $Src = Join-Path $Root "skills"
$Version = (Get-Content (Join-Path $Root "VERSION") -Raw).Trim()
$Retired = @("vibe-plan")  # v0.2에서 vibe-start로 합쳐짐
$Tools = @("claude", "codex", "antigravity", "grok", "hermes")
$Manifest = ".growit-vibe-manifest"  # 설치한 파일의 지문. 사용자가 고친 파일을 찾는 데 쓴다.

function Join-All([string[]]$parts) { $p = $parts[0]; foreach ($x in $parts[1..($parts.Count - 1)]) { $p = Join-Path $p $x }; $p }

function Get-Dest([string]$tool) {  # 도구별 스킬 폴더 (install.sh와 같다)
  if ($Project) {
    switch ($tool) {
      "claude" { return (Join-All @(".claude", "skills")) }
      "hermes" { return "" }  # Hermes는 프로젝트 폴더 스킬 없음
      default { return (Join-All @(".agents", "skills")) }
    }
  }
  switch ($tool) {
    "claude" { return (Join-All @($HOME, ".claude", "skills")) }
    "codex" { return (Join-All @($HOME, ".agents", "skills")) }
    "antigravity" { return (Join-All @($HOME, ".gemini", "config", "skills")) }
    "grok" { return (Join-All @($HOME, ".grok", "skills")) }
    "hermes" { return (Join-All @($HOME, ".hermes", "skills", "growit-vibe")) }
  }
}

function Get-InstalledVersion([string]$d) {
  $f = Join-All @($d, "vibe-start", "SKILL.md")
  if (-not (Test-Path $f)) { return "" }
  $m = Select-String -Path $f -Pattern '^  version: "(.*)"$' | Select-Object -First 1
  if ($m) { return $m.Matches[0].Groups[1].Value } else { return "" }
}

function Get-Fingerprints([string]$d) {  # "<해시>  <스킬/파일>" 줄 목록
  Push-Location $d
  try {
    Get-ChildItem -Directory -Filter "vibe-*" | ForEach-Object {
      Get-ChildItem $_.FullName -Recurse -File | ForEach-Object {
        $rel = (Resolve-Path -Relative $_.FullName) -replace '^\.[\\/]', '' -replace '\\', '/'
        "{0}  {1}" -f (Get-FileHash $_.FullName -Algorithm SHA256).Hash.ToLower(), $rel
      }
    }
  } finally { Pop-Location }
}

function Backup-Changed([string]$d, [string]$tool) {  # 덮어쓰기 전에, 사용자가 고친 설치본을 백업한다
  $mf = Join-Path $d $Manifest
  $old = @(); if (Test-Path $mf) { $old = @(Get-Content $mf) }
  $now = @(Get-Fingerprints $d)
  $changed = @()
  foreach ($s in Get-ChildItem $d -Directory -Filter "vibe-*") {
    $n = $s.Name
    $a = @($old | Where-Object { $_ -like "*  $n/*" } | Sort-Object)
    $b = @($now | Where-Object { $_ -like "*  $n/*" } | Sort-Object)
    if ($old.Count -eq 0 -or (Compare-Object $a $b)) { $changed += $n }
  }
  if ($changed.Count -gt 0) {
    $b = Join-All @($HOME, ".growit-vibe-backup", ("{0}-{1}" -f (Get-Date -Format "yyyyMMdd-HHmmss"), $PID), $tool)
    New-Item -ItemType Directory -Force $b | Out-Null
    foreach ($n in $changed) { Copy-Item -Recurse (Join-Path $d $n) (Join-Path $b $n) }
    if ($old.Count -gt 0) { Write-Host "  ! 직접 고친 스킬이 있어 백업했어요: $($changed -join ' ') → $b" }
    else { Write-Host "  · 예전 설치본을 백업했어요 → $b" }
  }
}

$RulesSrc = Join-All @($Root, "rules", "new-app-ask-first.md"); $RulesBegin = "<!-- growit-vibe:start"; $RulesEnd = "<!-- growit-vibe:end -->"

function Get-RulesFile([string]$tool) {  # 도구별 전역 규칙 파일(확인된 도구만). 프로젝트 설치는 건드리지 않는다
  if ($Project) { return "" }
  if ($tool -eq "claude") { return (Join-All @($HOME, ".claude", "CLAUDE.md")) }
  if ($tool -eq "codex") { $ch = $env:CODEX_HOME; if (-not $ch) { $ch = Join-Path $HOME ".codex" }; return (Join-Path $ch "AGENTS.md") }
  return ""
}

function Set-RulesFlag {  # -NoRules/-Rules를 기억한다. 규칙 파일이 없는 도구(antigravity·grok·hermes)에서도 "저장 전 검사"가 같이 꺼지고 켜지게 도구와 상관없이 적는다
  if ($Project) { return }
  $state = $env:GROWIT_VIBE_STATE; if (-not $state) { $state = Join-Path $HOME ".growit-vibe" }
  New-Item -ItemType Directory -Force $state | Out-Null
  $flag = Join-Path $state "no-rules"
  if ($Rules -eq "off") { [IO.File]::WriteAllText($flag, "") }
  if ($Rules -eq "on" -and (Test-Path $flag)) { Remove-Item -Force $flag }
}

function Write-Rules([string]$tool) {  # 규칙 파일 끝에 "새 앱은 질문부터" 블록을 넣는다(있으면 새 내용으로 바꾼다). -NoRules면 뺀다
  $f = Get-RulesFile $tool; if (-not $f) { return }
  $state = $env:GROWIT_VIBE_STATE; if (-not $state) { $state = Join-Path $HOME ".growit-vibe" }
  $flag = Join-Path $state "no-rules"
  $utf8 = New-Object Text.UTF8Encoding $false
  $old = ""; if (Test-Path $f) { $old = [IO.File]::ReadAllText($f) }
  $had = $old.Contains($RulesBegin)
  if ($had -and -not $old.Contains($RulesEnd)) { Write-Host "  ! 규칙 파일의 Growit 블록 끝 표시가 없어서 건드리지 않았어요: $f"; return }
  $rest = $old
  if ($had) {  # 우리 블록만 빼고 나머지는 그대로 둔다
    $i = $old.IndexOf($RulesBegin); $j = $old.IndexOf($RulesEnd, $i) + $RulesEnd.Length
    $rest = $old.Substring(0, $i) + $old.Substring($j).TrimStart("`r", "`n")
  }
  if (Test-Path $flag) {
    if ($had) { [IO.File]::WriteAllText($f, $rest, $utf8); Write-Host "  · 규칙을 뺐어요: $f" }
    return
  }
  if ((Test-Path $f) -and -not $had) {  # 처음 고칠 때 원본을 백업한다
    $b = Join-All @($HOME, ".growit-vibe-backup", ("rules-{0}-{1}" -f (Get-Date -Format "yyyyMMdd-HHmmss"), $PID))
    New-Item -ItemType Directory -Force $b | Out-Null
    Copy-Item $f (Join-Path $b ("{0}-{1}" -f $tool, (Split-Path $f -Leaf)))
    Write-Host "  · 규칙 파일 원본을 백업했어요 → $b"
  }
  New-Item -ItemType Directory -Force (Split-Path $f -Parent) | Out-Null
  $block = [IO.File]::ReadAllText($RulesSrc)
  if ($rest -and -not $rest.EndsWith("`n")) { $rest += "`n" }
  if ($rest -and -not $rest.EndsWith("`n`n") -and -not $rest.EndsWith("`n`r`n")) { $rest += "`n" }
  [IO.File]::WriteAllText($f, $rest + $block, $utf8)
  Write-Host "  · `"새 앱은 질문부터`", `"기획이 있으면 스킬부터`" 규칙을 넣었어요: $f (빼려면 -NoRules)"
}

function Write-GitTemplate {  # 새로 만드는 git 저장소에 "저장 전 검사"(hooks/pre-commit)가 들어가게 한다. 전역 설치만
  if ($Project) { return }
  if (-not (Get-Command git -ErrorAction SilentlyContinue)) { return }
  $state = $env:GROWIT_VIBE_STATE; if (-not $state) { $state = Join-Path $HOME ".growit-vibe" }
  $tplDir = Join-Path $state "git-template"; $tpl = $tplDir -replace '\\', '/'
  $cur = ("$(git config --global --get init.templateDir)".Trim()) -replace '\\', '/'
  if (Test-Path (Join-Path $state "no-rules")) {
    if ($cur -eq $tpl) { git config --global --unset init.templateDir; Write-Host "  · 저장 전 검사를 뺐어요(이미 만든 프로젝트는 .git/hooks/pre-commit을 지우면 돼요)" }
    return
  }
  if ($cur -and $cur -ne $tpl) { Write-Host "  · 이미 다른 git 템플릿($cur)을 쓰고 있어 저장 전 검사는 넣지 않았어요"; return }
  $hd = Join-Path $tplDir "hooks"; New-Item -ItemType Directory -Force $hd | Out-Null
  $hook = Join-Path $hd "pre-commit"
  $txt = [IO.File]::ReadAllText((Join-All @($Root, "hooks", "pre-commit"))) -replace "`r`n", "`n"  # 줄 끝은 LF여야 git이 실행한다
  [IO.File]::WriteAllText($hook, $txt, (New-Object Text.UTF8Encoding $false))
  if ($PSVersionTable.PSEdition -eq "Core" -and -not $IsWindows) { chmod +x $hook }
  if ($cur -ne $tpl) { git config --global init.templateDir $tpl; Write-Host "  · 새 프로젝트에 `"저장 전 검사`"(이름·이메일, 비밀 값)를 넣게 했어요 (빼려면 -NoRules)" }
}

function Install-One([string]$tool) {
  Set-RulesFlag
  if ($RulesOnly) { Write-Rules $tool; Write-GitTemplate; return }
  $d = Get-Dest $tool
  if (-not $d) { Write-Host "- ${tool}: 프로젝트 설치 미지원 (-Project 없이 다시 실행)"; return }
  New-Item -ItemType Directory -Force $d | Out-Null
  Backup-Changed $d $tool
  foreach ($old in $Retired) { $p = Join-Path $d $old; if (Test-Path $p) { Remove-Item -Recurse -Force $p } }
  $skills = @(Get-ChildItem $Src -Directory)
  foreach ($s in $skills) {
    $t = Join-Path $d $s.Name
    if (Test-Path $t) { Remove-Item -Recurse -Force $t }
    Copy-Item -Recurse $s.FullName $t
  }
  $lines = @(Get-Fingerprints $d)
  [IO.File]::WriteAllLines((Join-Path (Resolve-Path $d) $Manifest), [string[]]$lines)
  Write-Host "- ${tool}: $d 에 v$Version $($skills.Count)개 설치"
  Write-Rules $tool
  Write-GitTemplate
}

function Get-InstalledDirs {  # 설치된 폴더마다 @{Dir; Names}
  $seen = @{}; $out = @()
  foreach ($t in $Tools) {
    $d = Get-Dest $t
    if (-not $d -or -not (Test-Path (Join-Path $d "vibe-start")) -or $seen.ContainsKey($d)) { continue }
    $seen[$d] = 1
    $names = @($Tools | Where-Object { (Get-Dest $_) -eq $d }) -join "/"
    $out += [pscustomobject]@{ Dir = $d; Names = $names; First = $t }
  }
  return $out
}

function Show-Version {
  Write-Host "저장소: v$Version"
  foreach ($i in Get-InstalledDirs) {
    $v = Get-InstalledVersion $i.Dir; if (-not $v) { $v = "0.2 이하" }
    $hint = ""; if ($v -ne $Version) { $hint = " → install.ps1 update 필요" }
    Write-Host "- $($i.Names): v$v$hint"
  }
}

function Set-UpdateCheck {  # 새 버전 확인 스크립트를 도구와 상관없는 고정 위치에 둔다 (vibe-start가 부른다)
  $state = $env:GROWIT_VIBE_STATE; if (-not $state) { $state = Join-Path $HOME ".growit-vibe" }
  New-Item -ItemType Directory -Force $state | Out-Null
  $target = Join-All @($Root, "bin", "update-check.ps1")
  $body = "# Growit Vibe Skills 새 버전 확인 (install.ps1이 만듦)`r`n& '$($target -replace "'", "''")' @args`r`nexit `$LASTEXITCODE`r`n"
  [IO.File]::WriteAllText((Join-Path $state "update-check.ps1"), $body, (New-Object Text.UTF8Encoding $true))
}

function Test-Crowd([string]$tool) {  # 스킬이 너무 많으면 알린다(도구가 스킬 설명을 빼 버려 말만으로는 잘 안 불림)
  $dirs = @()
  if ($tool -eq "claude") { $dirs = @((Join-All @($HOME, ".claude", "skills"))) }
  elseif ($tool -eq "codex") {
    $ch = $env:CODEX_HOME; if (-not $ch) { $ch = Join-Path $HOME ".codex" }
    $dirs = @((Join-All @($HOME, ".agents", "skills")), (Join-Path $ch "skills"))
  } else { return }
  $n = 0
  foreach ($d in $dirs) { if (Test-Path $d) { $n += @(Get-ChildItem $d -Recurse -Depth 2 -Filter "SKILL.md" -ErrorAction SilentlyContinue).Count } }
  if ($n -gt 60) {
    Write-Host "  ! 스킬이 ${n}개 깔려 있어요. 많으면 AI가 스킬 설명을 못 보고 엉뚱한 스킬을 고를 수 있어요."
    Write-Host "    이럴 땐 /vibe-start 처럼 이름으로 부르거나, 안 쓰는 스킬을 정리하세요."
  }
}

switch ($Cmd) {
  { $_ -in $Tools } { Install-One $Cmd; Set-UpdateCheck; if (-not $Project) { Test-Crowd $Cmd } }
  "all" { foreach ($t in $Tools) { Install-One $t; if (-not $Project) { Test-Crowd $t } }; Set-UpdateCheck }
  { $_ -in "version", "--version" } { Show-Version; exit 0 }
  "update" {
    if (Test-Path (Join-Path $Root ".git")) {
      Write-Host "최신 버전 받는 중…"
      git -C $Root pull --ff-only
      if ($LASTEXITCODE -ne 0) {
        Write-Host "최신 버전을 받지 못했어요(인터넷 연결, GitHub 로그인, 이 폴더에서 직접 고친 파일을 확인하세요). 설치는 바꾸지 않았습니다."; exit 1
      }
    }
    if ($Project) { & $PSCommandPath _reinstall -Project } else { & $PSCommandPath _reinstall }; exit $LASTEXITCODE  # 새로 받은 install.ps1로 이어서 실행
  }
  "_reinstall" {
    $list = @(Get-InstalledDirs)
    if ($list.Count -eq 0) { Write-Host "설치된 곳이 없습니다. 먼저 install.ps1 <도구> 로 설치하세요."; exit 1 }
    foreach ($i in $list) { Install-One $i.First }
    Set-UpdateCheck
  }
  default {
    Get-Content $PSCommandPath -TotalCount 6 | Select-Object -Skip 1 | ForEach-Object { $_ -replace '^# ?', '' }
    exit 1
  }
}
Write-Host "완료(v$Version). 사용 중인 도구를 새로 시작하면 스킬이 보입니다."
exit 0
