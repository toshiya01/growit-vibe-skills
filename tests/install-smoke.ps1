# 설치·업데이트 시험 (Windows PowerShell 5.1 / PowerShell 7). 가짜 홈 폴더에서만 돌려 실제 설치를 건드리지 않는다.
# 실행: powershell -ExecutionPolicy Bypass -File tests\install-smoke.ps1   (통과하면 "ok", 실패하면 1로 끝남)
$ErrorActionPreference = "Stop"
try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch {}
$Repo = Split-Path $PSScriptRoot -Parent
$T = Join-Path ([IO.Path]::GetTempPath()) ("growit-smoke-" + [Guid]::NewGuid().ToString("N").Substring(0, 8))
$FakeHome = Join-Path $T "home"; New-Item -ItemType Directory -Force $FakeHome | Out-Null
# 자식 PowerShell이 가짜 홈을 쓰게 한다(Windows는 USERPROFILE·HOMEDRIVE·HOMEPATH, 그 밖은 HOME)
$env:HOME = $FakeHome; $env:USERPROFILE = $FakeHome
$env:HOMEDRIVE = [IO.Path]::GetPathRoot($FakeHome).TrimEnd('\', '/'); $env:HOMEPATH = $FakeHome.Substring($env:HOMEDRIVE.Length)
$env:GROWIT_VIBE_STATE = Join-Path $FakeHome ".growit-vibe"
$env:GIT_CONFIG_GLOBAL = Join-Path $T "gitconfig"
Remove-Item Env:CODEX_HOME -ErrorAction SilentlyContinue  # 설정돼 있으면 설치가 가짜 홈이 아니라 진짜 Codex 규칙 파일을 고친다
git config --global user.name t; git config --global user.email t@t; git config --global init.defaultBranch main; git config --global core.autocrlf false
$Ps = (Get-Process -Id $PID).Path
$script:Fail = 0
function Check([string]$name, [scriptblock]$test) {
  $r = $false; try { $r = [bool](& $test) } catch { $r = $false }
  if ($r) { "  ✓ $name" } else { "  ✗ $name"; $script:Fail = 1 }
}
function Run([string]$file, [string[]]$a) {  # 자식 PowerShell로 실행하고 출력(문자열)을 돌려준다
  $o = & $Ps -NoProfile -ExecutionPolicy Bypass -File $file @a 2>&1 | Out-String
  return $o
}
$N = @(Get-ChildItem (Join-Path $Repo "skills") -Directory).Count
$V = (Get-Content (Join-Path $Repo "VERSION") -Raw).Trim()

# 지금 작업 폴더 내용으로 "원격 저장소"와 "내려받은 폴더"를 만든다(커밋 안 한 변경도 시험되게)
$Origin = Join-Path $T "origin"; New-Item -ItemType Directory -Force $Origin | Out-Null
Get-ChildItem $Repo -Force | Where-Object { $_.Name -ne ".git" } | Copy-Item -Destination $Origin -Recurse -Force
git -C $Origin init -q; git -C $Origin add -A; git -C $Origin commit -qm v1
$W = Join-Path $T "work"; git clone -q $Origin $W
$Inst = Join-Path $W "install.ps1"

"설치"
$ClaudeMd = Join-Path $FakeHome ".claude/CLAUDE.md"; $CodexMd = Join-Path $FakeHome ".codex/AGENTS.md"
New-Item -ItemType Directory -Force (Join-Path $FakeHome ".claude") | Out-Null
[IO.File]::WriteAllText($ClaudeMd, "내 규칙`n", (New-Object Text.UTF8Encoding $false))
Run $Inst @("codex") | Out-Null
Check "codex 전역 설치: 스킬 ${N}개" { @(Get-ChildItem (Join-Path $FakeHome ".agents/skills") -Directory -Filter "vibe-*").Count -eq $N }
Run $Inst @("claude") | Out-Null
Check "claude 전역 설치: 스킬 ${N}개" { @(Get-ChildItem (Join-Path $FakeHome ".claude/skills") -Directory -Filter "vibe-*").Count -eq $N }
Check "참고 파일도 설치됨" { Test-Path (Join-Path $FakeHome ".claude/skills/vibe-start/references/templates.md") }
$UC = Join-Path $env:GROWIT_VIBE_STATE "update-check.ps1"
Check "새 버전 확인 프로그램 연결됨" { Test-Path $UC }
Check "버전 표시에 ${V}" { (Run $Inst @("version")) -match [regex]::Escape($V) }
Check "한글이 깨지지 않음" { (Run $Inst @("version")) -match "저장소" }
$Proj = Join-Path $T "proj"; New-Item -ItemType Directory -Force $Proj | Out-Null
Push-Location $Proj; Run $Inst @("codex", "-Project") | Out-Null; Pop-Location
Check "프로젝트 설치" { Test-Path (Join-Path $Proj ".agents/skills/vibe-build/SKILL.md") }

"규칙 파일(새 앱은 질문부터)"
function Count-Rules([string]$f) { if (-not (Test-Path $f)) { return 0 }; return ([regex]::Matches([IO.File]::ReadAllText($f), "growit-vibe:start")).Count }
Check "codex·claude 규칙 파일에 규칙이 들어감" { (Count-Rules $CodexMd) -eq 1 -and (Count-Rules $ClaudeMd) -eq 1 }
Check "원래 있던 내용은 그대로" { [IO.File]::ReadAllText($ClaudeMd).StartsWith("내 규칙") }
Check "처음 고칠 때 원본 백업" { @(Get-ChildItem (Join-Path $FakeHome ".growit-vibe-backup") -Recurse -Filter "claude-CLAUDE.md").Count -ge 1 }
Check "프로젝트 설치는 규칙 파일을 만들지 않음" { -not (Test-Path (Join-Path $Proj "AGENTS.md")) -and -not (Test-Path (Join-Path $Proj "CLAUDE.md")) }
Run $Inst @("claude") | Out-Null
Check "다시 설치해도 규칙은 한 번만" { (Count-Rules $ClaudeMd) -eq 1 }
Run $Inst @("claude", "-NoRules") | Out-Null
Check "-NoRules: 규칙만 빠지고 내 내용은 남음" { (Count-Rules $ClaudeMd) -eq 0 -and [IO.File]::ReadAllText($ClaudeMd).StartsWith("내 규칙") }
Run $Inst @("claude") | Out-Null
Check "뺀 뒤에는 다시 설치해도 안 넣음" { (Count-Rules $ClaudeMd) -eq 0 }
Run $Inst @("claude", "-Rules") | Out-Null
Check "-Rules: 다시 넣음" { (Count-Rules $ClaudeMd) -eq 1 }

"저장 전 검사"
function GitTry([string[]]$a) {  # git을 돌리고 끝 코드와 출력을 돌려준다(실패해도 시험이 멈추지 않게)
  $ErrorActionPreference = "Continue"
  $o = (& git @a 2>&1 | Out-String)
  return [pscustomobject]@{ Code = $LASTEXITCODE; Out = $o }
}
$Tpl = (Join-Path $env:GROWIT_VIBE_STATE "git-template") -replace '\\', '/'
Check "새 저장소에 저장 전 검사가 들어가게 설정됨" { ("$(git config --global init.templateDir)".Trim() -replace '\\', '/') -eq $Tpl -and (Test-Path (Join-Path $Tpl "hooks/pre-commit")) }
Check "검사 파일의 줄 끝이 LF" { -not [IO.File]::ReadAllText((Join-Path $Tpl "hooks/pre-commit")).Contains("`r") }
$App = Join-Path $T "app"; New-Item -ItemType Directory -Force $App | Out-Null
git -C $App init -q; [IO.File]::WriteAllText((Join-Path $App "PLAN.md"), "plan`n"); git -C $App add -A
Check "git init 하면 검사가 들어 있음" { Test-Path (Join-Path $App ".git/hooks/pre-commit") }
$RealCfg = $env:GIT_CONFIG_GLOBAL; $EmptyCfg = Join-Path $T "empty-gitconfig"; [IO.File]::WriteAllText($EmptyCfg, "")
$env:GIT_CONFIG_GLOBAL = $EmptyCfg; $g = GitTry @("-C", $App, "commit", "-m", "a"); $env:GIT_CONFIG_GLOBAL = $RealCfg
# 맥은 git이 작성자를 지어내 그냥 저장하므로 우리 검사가 막는다. 리눅스·Windows는 git이 먼저 스스로 막는다("identity unknown")
Check "이름·이메일이 없으면 저장이 막힘(우리 안내 또는 git의 안내)" { $g.Code -ne 0 -and $g.Out -match "--no-verify|identity unknown|user\.name" }
Check "이름·이메일이 있으면 저장됨" { (GitTry @("-C", $App, "commit", "-qm", "a")).Code -eq 0 }
[IO.File]::WriteAllText((Join-Path $App ".env"), "KEY=1`n"); [IO.File]::WriteAllText((Join-Path $App ".env.example"), "KEY=`n"); git -C $App add -A
Check ".env는 저장이 막힘" { (GitTry @("-C", $App, "commit", "-qm", "b")).Code -ne 0 }
git -C $App rm -q --cached .env
Check ".env.example은 저장됨" { (GitTry @("-C", $App, "commit", "-qm", "b")).Code -eq 0 }
[IO.File]::WriteAllText((Join-Path $App "a.js"), ("const k = `"sk-" + ("x" * 40) + "`"`n")); git -C $App add a.js
Check "코드에 든 비밀 열쇠는 저장이 막힘" { (GitTry @("-C", $App, "commit", "-qm", "c")).Code -ne 0 }
$Other = Join-Path $T "other"; New-Item -ItemType Directory -Force $Other | Out-Null
git -C $Other init -q; [IO.File]::WriteAllText((Join-Path $Other ".env"), "KEY=1`n"); git -C $Other add -A
Check "PLAN.md 없는 다른 프로젝트는 막지 않음" { (GitTry @("-C", $Other, "commit", "-qm", "a")).Code -eq 0 }
$OldP = Join-Path $T "oldproj"; New-Item -ItemType Directory -Force $OldP | Out-Null
git -C $OldP init -q --template=; [IO.File]::WriteAllText((Join-Path $OldP "PLAN.md"), "plan`n")
Push-Location $OldP; Run $UC @() | Out-Null; Pop-Location
Check "예전에 만든 프로젝트는 새 버전 확인 때 검사가 들어감" { Test-Path (Join-Path $OldP ".git/hooks/pre-commit") }
$Mine = Join-Path $T "mine"; New-Item -ItemType Directory -Force $Mine | Out-Null
git -C $Mine init -q --template=; [IO.File]::WriteAllText((Join-Path $Mine "PLAN.md"), "plan`n")
New-Item -ItemType Directory -Force (Join-Path $Mine ".git/hooks") | Out-Null; [IO.File]::WriteAllText((Join-Path $Mine ".git/hooks/pre-commit"), "#!/bin/sh`n")
Push-Location $Mine; Run $UC @() | Out-Null; Pop-Location
Check "사용자가 직접 넣은 검사는 건드리지 않음" { [IO.File]::ReadAllText((Join-Path $Mine ".git/hooks/pre-commit")) -eq "#!/bin/sh`n" }
Run $Inst @("claude", "-NoRules") | Out-Null
Check "-NoRules: git 설정도 원래대로" { -not "$(git config --global init.templateDir)".Trim() }
git config --global init.templateDir "C:/my-template"; Run $Inst @("claude", "-Rules") | Out-Null
Check "이미 다른 git 템플릿을 쓰면 건드리지 않음" { "$(git config --global init.templateDir)".Trim() -eq "C:/my-template" }
git config --global --unset init.templateDir; Run $Inst @("claude") | Out-Null
Check "다시 설치하면 설정이 돌아옴" { ("$(git config --global init.templateDir)".Trim() -replace '\\', '/') -eq $Tpl }
Run $Inst @("antigravity", "-NoRules") | Out-Null
Check "규칙 파일이 없는 도구(antigravity)의 -NoRules도 git 설정을 끔" { -not "$(git config --global init.templateDir)".Trim() }
Run $Inst @("antigravity", "-Rules") | Out-Null
Check "그 도구의 -Rules로 다시 켬" { ("$(git config --global init.templateDir)".Trim() -replace '\\', '/') -eq $Tpl }

"다시 설치·백업"
Add-Content (Join-Path $FakeHome ".claude/skills/vibe-fix/SKILL.md") "내가 고침"
Run $Inst @("claude") | Out-Null
Check "고친 파일은 덮어쓰기 전에 백업" { @(Get-ChildItem (Join-Path $FakeHome ".growit-vibe-backup") -Recurse -Filter SKILL.md -ErrorAction SilentlyContinue | Where-Object { $_.FullName -like "*vibe-fix*" }).Count -gt 0 }
Check "다시 설치하면 원본으로 돌아옴" { (Get-FileHash (Join-Path $W "skills/vibe-fix/SKILL.md")).Hash -eq (Get-FileHash (Join-Path $FakeHome ".claude/skills/vibe-fix/SKILL.md")).Hash }
$old = Join-Path $FakeHome ".claude/skills/vibe-plan"; New-Item -ItemType Directory -Force $old | Out-Null; Set-Content (Join-Path $old "SKILL.md") "x"
Run $Inst @("claude") | Out-Null
Check "합쳐진 예전 스킬(vibe-plan)은 지워짐" { -not (Test-Path $old) }

"새 버전 확인"
Check "최신이면 조용함" { (Run $UC @()).Trim() -eq "" }
Check "--force: 최신이면 UP_TO_DATE" { (Run $UC @("--force")) -match "UP_TO_DATE $([regex]::Escape($V))" }
$New = "99.0.0"
[IO.File]::WriteAllText((Join-Path $Origin "VERSION"), "$New`n")
foreach ($f in Get-ChildItem (Join-Path $Origin "skills") -Recurse -Filter SKILL.md) {
  $c = [IO.File]::ReadAllText($f.FullName); [IO.File]::WriteAllText($f.FullName, $c.Replace("version: `"$V`"", "version: `"$New`""))
}
$cl = Join-Path $Origin "CHANGELOG.md"
[IO.File]::WriteAllText($cl, "## v$New — 시험`n- 시험용 새 기능이에요. 🤖`n`n" + [IO.File]::ReadAllText($cl))
git -C $Origin commit -qam v2
Check "6시간 안에는 다시 확인하지 않음(저장해 둔 결과)" { (Run $UC @()).Trim() -eq "" }
$out = Run $UC @("--force")
Check "새 버전 알림" { $out -match "UPGRADE_AVAILABLE $([regex]::Escape($V)) $New" }
Check "알림에 AI 안내가 붙음" { $out -match "\[AI 안내\].*--update" }
Run $UC @("--snooze") | Out-Null
Check "미루면 조용함" { (Run $UC @()).Trim() -eq "" }
$out = Run $UC @("--update")
Check "업데이트 성공" { $out -match "JUST_UPGRADED $([regex]::Escape($V)) $New" }
Check "바뀐 내용(쉬운 말)이 나옴" { $out -match "시험용 새 기능" }
Check "업데이트 뒤 AI 안내가 붙음" { $out -match "\[AI 안내\].*다시 시작" }
Check "설치된 스킬이 새 버전" { (Get-Content (Join-Path $FakeHome ".claude/skills/vibe-start/SKILL.md") -Raw) -match "version: `"$New`"" }
Check "업데이트 뒤에는 조용함" { (Run $UC @()).Trim() -eq "" }
git -C $W remote set-url origin (Join-Path $T "no-such-place")
Check "인터넷이 안 되면 조용히 넘어감" { (Run $UC @("--force")).Trim() -eq "" }
Run $UC @("--off") | Out-Null
Check "--off 하면 확인 안 함" { (Run $UC @("--force")).Trim() -eq "" }

try { Remove-Item -Recurse -Force $T -ErrorAction SilentlyContinue } catch {}
if ($script:Fail -eq 0) { "ok"; exit 0 } else { "실패 있음"; exit 1 }
