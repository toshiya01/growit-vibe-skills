#!/usr/bin/env bash
# 설치·업데이트 시험 (맥·리눅스). 가짜 홈 폴더에서만 돌려 실제 설치를 건드리지 않는다.
# 실행: tests/install-smoke.sh   (통과하면 "ok", 실패하면 어디서 틀렸는지 알리고 1로 끝남)
set -uo pipefail
REPO="$(cd "$(dirname "$0")/.." && pwd)"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
export HOME="$T/home" GROWIT_VIBE_STATE="$T/home/.growit-vibe" GIT_CONFIG_GLOBAL="$T/gitconfig"
unset CODEX_HOME  # 설정돼 있으면 설치가 가짜 홈이 아니라 진짜 Codex 규칙 파일을 고친다
mkdir -p "$HOME"; git config --global user.name t; git config --global user.email t@t; git config --global init.defaultBranch main
fail=0; ok() { echo "  ✓ $1"; }; bad() { echo "  ✗ $1"; fail=1; }
check() { if eval "$2" >/dev/null 2>&1; then ok "$1"; else bad "$1"; fi; }
N="$(ls -d "$REPO"/skills/*/ | wc -l | tr -d ' ')"; V="$(cat "$REPO/VERSION")"

# 지금 작업 폴더 내용으로 "원격 저장소"와 "내려받은 폴더"를 만든다(커밋 안 한 변경도 시험되게)
mkdir "$T/origin"; (cd "$REPO" && tar cf - --exclude .git .) | (cd "$T/origin" && tar xf -)
git -C "$T/origin" init -q; git -C "$T/origin" add -A; git -C "$T/origin" commit -qm v1
git clone -q "$T/origin" "$T/work"; W="$T/work"

echo "설치"
mkdir -p "$HOME/.claude"; echo "내 규칙" > "$HOME/.claude/CLAUDE.md"
"$W/install.sh" codex >/dev/null 2>&1; check "codex 전역 설치: 스킬 ${N}개" '[ "$(ls -d "$HOME"/.agents/skills/vibe-*/ | wc -l | tr -d " ")" = "$N" ]'
"$W/install.sh" claude >/dev/null 2>&1; check "claude 전역 설치: 스킬 ${N}개" '[ "$(ls -d "$HOME"/.claude/skills/vibe-*/ | wc -l | tr -d " ")" = "$N" ]'
check "참고 파일도 설치됨" '[ -f "$HOME/.claude/skills/vibe-start/references/templates.md" ]'
check "새 버전 확인 프로그램 연결됨" '[ -x "$GROWIT_VIBE_STATE/update-check" ]'
check "버전 표시에 ${V}" 'o="$("$W/install.sh" --version 2>&1 || true)"; grep -q "$V" <<<"$o"'
check "인자 없이 실행하면 사용법을 보여 줌" 'o="$("$W/install.sh" 2>&1 || true)"; grep -q "install.sh" <<<"$o"'
mkdir "$T/proj"; (cd "$T/proj" && "$W/install.sh" codex --project >/dev/null 2>&1)
check "프로젝트 설치" '[ -f "$T/proj/.agents/skills/vibe-build/SKILL.md" ]'

echo "규칙 파일(새 앱은 질문부터)"
check "codex·claude 규칙 파일에 규칙이 들어감" 'grep -q "growit-vibe:start" "$HOME/.codex/AGENTS.md" && grep -q "growit-vibe:start" "$HOME/.claude/CLAUDE.md"'
check "원래 있던 내용은 그대로" 'head -1 "$HOME/.claude/CLAUDE.md" | grep -qx "내 규칙"'
check "처음 고칠 때 원본 백업" '[ "$(cat "$HOME"/.growit-vibe-backup/rules-*/claude-CLAUDE.md)" = "내 규칙" ]'
check "프로젝트 설치는 규칙 파일을 만들지 않음" '[ ! -e "$T/proj/AGENTS.md" ] && [ ! -e "$T/proj/CLAUDE.md" ]'
"$W/install.sh" claude >/dev/null 2>&1
check "다시 설치해도 규칙은 한 번만" '[ "$(grep -c "growit-vibe:start" "$HOME/.claude/CLAUDE.md")" = 1 ]'
"$W/install.sh" claude --no-rules >/dev/null 2>&1
check "--no-rules: 규칙만 빠지고 내 내용은 남음" '! grep -q "growit-vibe" "$HOME/.claude/CLAUDE.md" && grep -qx "내 규칙" "$HOME/.claude/CLAUDE.md"'
"$W/install.sh" claude >/dev/null 2>&1
check "뺀 뒤에는 다시 설치해도 안 넣음" '! grep -q "growit-vibe" "$HOME/.claude/CLAUDE.md"'
"$W/install.sh" claude --rules >/dev/null 2>&1
check "--rules: 다시 넣음" '[ "$(grep -c "growit-vibe:start" "$HOME/.claude/CLAUDE.md")" = 1 ]'

echo "저장 전 검사"
TPL="$GROWIT_VIBE_STATE/git-template"
check "새 저장소에 저장 전 검사가 들어가게 설정됨" '[ "$(git config --global init.templateDir)" = "$TPL" ] && [ -x "$TPL/hooks/pre-commit" ]'
mkdir "$T/app"; git -C "$T/app" init -q; echo 계획 > "$T/app/PLAN.md"; git -C "$T/app" add -A
check "git init 하면 검사가 들어 있음" '[ -x "$T/app/.git/hooks/pre-commit" ]'
: > "$T/empty-gitconfig"
# 맥은 git이 컴퓨터 이름으로 작성자를 지어내 그냥 저장하므로 우리 검사가 막는다. 리눅스·Windows는 git이 먼저 스스로 막는다("identity unknown")
check "이름·이메일이 없으면 저장이 막힘(우리 안내 또는 git의 안내)" 'o="$(GIT_CONFIG_GLOBAL="$T/empty-gitconfig" git -C "$T/app" commit -m a 2>&1)"; [ $? -ne 0 ] && grep -qE "AI 안내.*묻는다|identity unknown|user\.name" <<<"$o" && [ -z "$(git -C "$T/app" rev-list --all 2>/dev/null)" ]'
check "검사만 따로 돌려도 이름·이메일이 없으면 막고 AI 안내를 냄" 'o="$(cd "$T/app" && GIT_CONFIG_GLOBAL="$T/empty-gitconfig" sh .git/hooks/pre-commit 2>&1)"; [ $? -ne 0 ] && grep -q "AI 안내.*묻는다" <<<"$o"'
check "이름·이메일이 있으면 저장됨" 'git -C "$T/app" commit -qm a'
echo "KEY=1" > "$T/app/.env"; echo "KEY=" > "$T/app/.env.example"; git -C "$T/app" add -A
check ".env는 저장이 막힘" '! git -C "$T/app" commit -qm b'
git -C "$T/app" rm -q --cached .env
check ".env.example은 저장됨" 'git -C "$T/app" commit -qm b'
FAKE="sk-$(printf 'x%.0s' $(seq 1 40))"  # 가짜 열쇠는 실행할 때 만든다(파일에 적으면 GitHub가 진짜로 보고 올리기를 막는다)
echo "const k = \"$FAKE\"" > "$T/app/a.js"; git -C "$T/app" add -A
check "코드에 든 비밀 열쇠는 저장이 막힘" '! git -C "$T/app" commit -qm c'
mkdir "$T/other"; git -C "$T/other" init -q; echo "KEY=1" > "$T/other/.env"; git -C "$T/other" add -A
check "PLAN.md 없는 다른 프로젝트는 막지 않음" 'git -C "$T/other" commit -qm a'
mkdir "$T/old"; git -C "$T/old" init -q --template=; echo 계획 > "$T/old/PLAN.md"
check "예전에 만든 프로젝트는 새 버전 확인 때 검사가 들어감" '(cd "$T/old" && "$GROWIT_VIBE_STATE/update-check" >/dev/null 2>&1; [ -x .git/hooks/pre-commit ])'
mkdir "$T/mine"; git -C "$T/mine" init -q --template=; echo 계획 > "$T/mine/PLAN.md"; mkdir -p "$T/mine/.git/hooks"; echo "#!/bin/sh" > "$T/mine/.git/hooks/pre-commit"
check "사용자가 직접 넣은 검사는 건드리지 않음" '(cd "$T/mine" && "$GROWIT_VIBE_STATE/update-check" >/dev/null 2>&1; [ "$(cat .git/hooks/pre-commit)" = "#!/bin/sh" ])'
"$W/install.sh" claude --no-rules >/dev/null 2>&1
check "--no-rules: git 설정도 원래대로" '[ -z "$(git config --global init.templateDir)" ]'
git config --global init.templateDir "$T/my-template"; "$W/install.sh" claude --rules >/dev/null 2>&1
check "이미 다른 git 템플릿을 쓰면 건드리지 않음" '[ "$(git config --global init.templateDir)" = "$T/my-template" ]'
git config --global --unset init.templateDir; "$W/install.sh" claude >/dev/null 2>&1
check "다시 설치하면 설정이 돌아옴" '[ "$(git config --global init.templateDir)" = "$TPL" ]'
"$W/install.sh" antigravity --no-rules >/dev/null 2>&1
check "규칙 파일이 없는 도구(antigravity)의 --no-rules도 git 설정을 끔" '[ -z "$(git config --global init.templateDir)" ]'
"$W/install.sh" antigravity --rules >/dev/null 2>&1
check "그 도구의 --rules로 다시 켬" '[ "$(git config --global init.templateDir)" = "$TPL" ]'

echo "다시 설치·백업"
echo "내가 고침" >> "$HOME/.claude/skills/vibe-fix/SKILL.md"
out="$("$W/install.sh" claude 2>&1)"
check "고친 파일은 덮어쓰기 전에 백업" '[ -n "$(find "$HOME/.growit-vibe-backup" -name SKILL.md -path "*vibe-fix*" 2>/dev/null)" ]'
check "다시 설치하면 원본으로 돌아옴" 'cmp -s "$W/skills/vibe-fix/SKILL.md" "$HOME/.claude/skills/vibe-fix/SKILL.md"'
mkdir -p "$HOME/.claude/skills/vibe-plan"; touch "$HOME/.claude/skills/vibe-plan/SKILL.md"; "$W/install.sh" claude >/dev/null 2>&1
check "합쳐진 예전 스킬(vibe-plan)은 지워짐" '[ ! -e "$HOME/.claude/skills/vibe-plan" ]'
( "$W/install.sh" codex >/dev/null 2>&1 & "$W/install.sh" claude >/dev/null 2>&1 & wait )
check "두 개를 동시에 설치해도 깨지지 않음" '[ -x "$GROWIT_VIBE_STATE/update-check" ] && [ -f "$HOME/.agents/skills/vibe-start/SKILL.md" ]'

echo "새 버전 확인"
UC="$GROWIT_VIBE_STATE/update-check"
check "최신이면 조용함" '[ -z "$("$UC")" ]'
check "--force: 최신이면 UP_TO_DATE" '"$UC" --force | grep -q "^UP_TO_DATE $V"'
NEW="99.0.0"; echo "$NEW" > "$T/origin/VERSION"
sed -i.bak "s/version: \"$V\"/version: \"$NEW\"/" "$T/origin"/skills/*/SKILL.md; rm -f "$T/origin"/skills/*/SKILL.md.bak
printf '## v%s — 시험\n- 시험용 새 기능이에요. 🤖\n\n%s\n' "$NEW" "$(cat "$T/origin/CHANGELOG.md")" > "$T/origin/CHANGELOG.md"
git -C "$T/origin" commit -qam v2
check "6시간 안에는 다시 확인하지 않음(저장해 둔 결과)" '[ -z "$("$UC")" ]'
out="$("$UC" --force)"
check "새 버전 알림" 'grep -q "^UPGRADE_AVAILABLE $V $NEW" <<<"$out"'
check "알림에 AI 안내가 붙음" 'grep -q "^\[AI 안내\].*--update" <<<"$out"'
"$UC" --snooze; check "미루면 조용함" '[ -z "$("$UC")" ]'
out="$("$UC" --update)"
check "업데이트 성공" 'grep -q "^JUST_UPGRADED $V $NEW" <<<"$out"'
check "바뀐 내용(쉬운 말)이 나옴" 'grep -q "시험용 새 기능" <<<"$out"'
check "업데이트 뒤 AI 안내가 붙음" 'grep -q "^\[AI 안내\].*다시 시작" <<<"$out"'
check "설치된 스킬이 새 버전" 'grep -q "version: \"$NEW\"" "$HOME/.claude/skills/vibe-start/SKILL.md" && grep -q "version: \"$NEW\"" "$HOME/.agents/skills/vibe-start/SKILL.md"'
check "업데이트 뒤에는 조용함" '[ -z "$("$UC")" ]'
git -C "$W" remote set-url origin "$T/없는곳"; check "인터넷이 안 되면 조용히 넘어감" 'o="$("$UC" --force)"; [ -z "$o" ]'
"$UC" --off; check "--off 하면 확인 안 함" '[ -z "$("$UC" --force)" ]'

[ $fail = 0 ] && echo "ok" || { echo "실패 있음"; exit 1; }
