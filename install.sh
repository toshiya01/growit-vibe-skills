#!/usr/bin/env bash
# Growit Vibe Skills 설치·업데이트
#   ./install.sh <claude|codex|antigravity|grok|hermes|all> [--project] [--link]
#   ./install.sh update [--project]     최신 버전 받기(git pull) + 설치된 곳 모두 다시 설치
#   ./install.sh --version [--project]  저장소 버전과 설치된 버전 비교
# --project: 현재 폴더(프로젝트)에만 설치. 없으면 내 컴퓨터 전체(전역)에 설치.
# --link   : 복사 대신 링크. git pull만 하면 바로 반영된다(스킬을 고치는 사람용).
# --no-rules: AI 규칙 파일에 "새 앱은 질문부터" 규칙을 넣지 않는다(이미 넣었으면 뺀다). 다시 넣으려면 --rules.
#   전역 설치 때 claude는 ~/.claude/CLAUDE.md, codex는 ~/.codex/AGENTS.md 끝에 몇 줄을 넣는다(원래 내용은 그대로, 처음 한 번 백업).
#   전역 설치는 git 설정(init.templateDir)도 바꿔, 새로 만드는 저장소에 "저장 전 검사"를 넣는다(PLAN.md가 있는 프로젝트에서만 동작).
#   --no-rules는 이것도 같이 끈다. 이미 다른 templateDir을 쓰고 있으면 건드리지 않는다.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"; SRC="$ROOT/skills"
VERSION="$(cat "$ROOT/VERSION")"
RETIRED="vibe-plan"  # v0.2에서 vibe-start로 합쳐짐
TOOLS="claude codex antigravity grok hermes"
MANIFEST=".growit-vibe-manifest"  # 설치한 파일의 지문. 사용자가 고친 파일을 찾는 데 쓴다.

RULES_SRC="$ROOT/rules/new-app-ask-first.md"; RULES_BEGIN="<!-- growit-vibe:start"; RULES_END="<!-- growit-vibe:end -->"

CMD=""; SCOPE=""; LINK=""; RULES=""; RULESONLY=""
for a in "$@"; do
  case "$a" in
    --project) SCOPE="--project" ;;
    --link) LINK=1 ;;
    --no-rules) RULES=off ;;
    --rules) RULES=on ;;
    --rules-only) RULESONLY=1 ;;
    *) CMD="$a" ;;
  esac
done

dest() {  # 도구별 스킬 폴더 (공식 문서 기준, 2026-12)
  if [ "$SCOPE" = "--project" ]; then
    case "$1" in
      claude) echo ".claude/skills" ;;
      codex|antigravity|grok) echo ".agents/skills" ;;
      hermes) echo "" ;;  # Hermes는 프로젝트 폴더 스킬 없음
    esac
  else
    case "$1" in
      claude) echo "$HOME/.claude/skills" ;;
      codex) echo "$HOME/.agents/skills" ;;
      antigravity) echo "$HOME/.gemini/config/skills" ;;
      grok) echo "$HOME/.grok/skills" ;;
      hermes) echo "$HOME/.hermes/skills/growit-vibe" ;;
    esac
  fi
}

installed_version() {  # $1 = 스킬 폴더. 설치된 vibe-start의 버전(없으면 빈 값)
  local f="$1/vibe-start/SKILL.md"
  [ -f "$f" ] && sed -n 's/^  version: "\(.*\)"$/\1/p' "$f" | head -1 || true
}

backup_changed() {  # 덮어쓰기 전에, 사용자가 고친 설치본을 백업한다
  local d="$1" tool="$2" changed="" n
  for s in "$d"/vibe-*/; do
    [ -d "$s" ] || continue; [ -L "${s%/}" ] && continue  # 링크는 원본이 저장소라 백업 불필요
    n="$(basename "$s")"
    if [ -f "$d/$MANIFEST" ]; then
      # 지문과 다르거나, 지문에 없는 새 파일이 있으면 "고친 것"
      if ! (cd "$d" && grep " $n/" "$MANIFEST" | shasum -a 256 -c --status 2>/dev/null) \
         || [ "$(cd "$d" && find "$n" -type f | wc -l)" -ne "$(grep -c " $n/" "$d/$MANIFEST" || true)" ]; then
        changed="$changed $n"
      fi
    else
      changed="$changed $n"  # 지문이 없는 예전 설치본(v0.2 이하)은 확인할 수 없어 일단 백업
    fi
  done
  if [ -n "$changed" ]; then
    local b; b="$HOME/.growit-vibe-backup/$(date +%Y%m%d-%H%M%S)-$$/$tool"
    mkdir -p "$b"; for n in $changed; do cp -R "$d/$n" "$b/$n"; done
    if [ -f "$d/$MANIFEST" ]; then
      echo "  ! 직접 고친 스킬이 있어 백업했어요:$changed → $b"
    else
      echo "  · 예전 설치본을 백업했어요 → $b"
    fi
  fi
}

rules_file() {  # 도구별 전역 규칙 파일(확인된 도구만). 프로젝트 설치는 건드리지 않는다(프로젝트 규칙 파일은 vibe-start가 만든다)
  [ "$SCOPE" = "--project" ] && return 0
  case "$1" in
    claude) echo "$HOME/.claude/CLAUDE.md" ;;
    codex) echo "${CODEX_HOME:-$HOME/.codex}/AGENTS.md" ;;
  esac
}

set_rules_flag() {  # --no-rules/--rules를 기억한다. 규칙 파일이 없는 도구(antigravity·grok·hermes)에서도 "저장 전 검사"가 같이 꺼지고 켜지게 도구와 상관없이 적는다
  [ "$SCOPE" = "--project" ] && return 0
  local state="${GROWIT_VIBE_STATE:-$HOME/.growit-vibe}"
  mkdir -p "$state"
  case "$RULES" in off) touch "$state/no-rules" ;; on) rm -f "$state/no-rules" ;; esac
}

write_rules() {  # $1 = 도구. 규칙 파일 끝에 "새 앱은 질문부터" 블록을 넣는다(있으면 새 내용으로 바꾼다). --no-rules면 뺀다
  local tool="$1" f state="${GROWIT_VIBE_STATE:-$HOME/.growit-vibe}" tmp had=""
  f="$(rules_file "$tool")"; [ -n "$f" ] || return 0
  [ -f "$f" ] && grep -qF "$RULES_BEGIN" "$f" && had=1
  if [ -n "$had" ] && ! grep -qF "$RULES_END" "$f"; then
    echo "  ! 규칙 파일의 Growit 블록 끝 표시가 없어서 건드리지 않았어요: $f"; return 0
  fi
  tmp="$(mktemp)"
  if [ -f "$f" ]; then  # 우리 블록만 빼고 나머지는 그대로 둔다
    awk -v b="$RULES_BEGIN" -v e="$RULES_END" 'index($0,b)==1{skip=1} !skip{print} skip&&index($0,e)==1{skip=0}' "$f" > "$tmp"
  fi
  if [ -f "$state/no-rules" ]; then
    if [ -n "$had" ]; then cat "$tmp" > "$f"; echo "  · 규칙을 뺐어요: $f"; fi
    rm -f "$tmp"; return 0
  fi
  if [ -f "$f" ] && [ -z "$had" ]; then  # 처음 고칠 때 원본을 백업한다
    local b; b="$HOME/.growit-vibe-backup/rules-$(date +%Y%m%d-%H%M%S)-$$"; mkdir -p "$b"; cp "$f" "$b/$tool-$(basename "$f")"
    echo "  · 규칙 파일 원본을 백업했어요 → $b"
  fi
  mkdir -p "$(dirname "$f")"
  [ -s "$tmp" ] && [ -n "$(tail -n 1 "$tmp")" ] && echo >> "$tmp"
  cat "$RULES_SRC" >> "$tmp"
  cat "$tmp" > "$f"; rm -f "$tmp"   # 덮어쓰기(mv 아님): 링크로 연결된 규칙 파일도 그대로 유지
  echo "  · \"새 앱은 질문부터\", \"기획이 있으면 스킬부터\" 규칙을 넣었어요: $f (빼려면 --no-rules)"
}

write_git_template() {  # 새로 만드는 git 저장소에 "저장 전 검사"(hooks/pre-commit)가 들어가게 한다. 전역 설치만
  [ "$SCOPE" = "--project" ] && return 0
  command -v git >/dev/null 2>&1 || return 0
  local state="${GROWIT_VIBE_STATE:-$HOME/.growit-vibe}" tpl cur
  tpl="$state/git-template"; cur="$(git config --global --get init.templateDir 2>/dev/null || true)"
  if [ -f "$state/no-rules" ]; then
    if [ "$cur" = "$tpl" ]; then git config --global --unset init.templateDir || true; echo "  · 저장 전 검사를 뺐어요(이미 만든 프로젝트는 .git/hooks/pre-commit을 지우면 돼요)"; fi
    return 0
  fi
  if [ -n "$cur" ] && [ "$cur" != "$tpl" ]; then
    echo "  · 이미 다른 git 템플릿($cur)을 쓰고 있어 저장 전 검사는 넣지 않았어요"; return 0
  fi
  mkdir -p "$tpl/hooks"; cp "$ROOT/hooks/pre-commit" "$tpl/hooks/pre-commit"; chmod +x "$tpl/hooks/pre-commit"
  if [ "$cur" != "$tpl" ]; then  # 동시에 설치하면 git 설정 잠금으로 실패할 수 있다(다음 설치 때 다시 시도)
    git config --global init.templateDir "$tpl" 2>/dev/null && echo "  · 새 프로젝트에 \"저장 전 검사\"(이름·이메일, 비밀 값)를 넣게 했어요 (빼려면 --no-rules)" || true
  fi
}

install_one() {  # $1 = 도구, $2 = link 여부(1이면 링크)
  local tool="$1" link="${2:-}" d n
  set_rules_flag
  if [ -n "$RULESONLY" ]; then write_rules "$tool"; write_git_template; return; fi
  d="$(dest "$tool")"
  if [ -z "$d" ]; then echo "- $tool: 프로젝트 설치 미지원 (--project 없이 다시 실행)"; return; fi
  mkdir -p "$d"
  backup_changed "$d" "$tool"
  for old in $RETIRED; do rm -rf "${d:?}/$old"; done  # 예전 버전에서 합쳐진 스킬 정리
  for s in "$SRC"/*/; do
    n="$(basename "$s")"
    rm -rf "${d:?}/$n"
    if [ -n "$link" ]; then ln -s "$SRC/$n" "$d/$n"; else cp -R "$s" "$d/$n"; fi
  done
  if [ -n "$link" ]; then
    rm -f "$d/$MANIFEST"
  else
    (cd "$d" && find vibe-* -type f -print0 | xargs -0 shasum -a 256 > "$MANIFEST")
  fi
  echo "- $tool: $d 에 v$VERSION $(ls -d "$SRC"/*/ | wc -l | tr -d ' ')개 $([ -n "$link" ] && echo 링크 || echo 설치)"
  write_rules "$tool"
  write_git_template
}

crowd_check() {  # $1 = 도구. 스킬이 너무 많이 깔려 있으면 알린다(도구가 스킬 설명을 빼 버려 말만으로는 잘 안 불림)
  local n=0 d
  case "$1" in
    claude) set -- "$HOME/.claude/skills" ;;
    codex) set -- "$HOME/.agents/skills" "${CODEX_HOME:-$HOME/.codex}/skills" ;;
    *) return 0 ;;
  esac
  for d in "$@"; do [ -d "$d" ] && n=$((n + $(find -L "$d" -maxdepth 3 -name SKILL.md 2>/dev/null | wc -l))); done
  if [ "$n" -gt 60 ]; then
    echo "  ! 스킬이 ${n}개 깔려 있어요. 많으면 AI가 스킬 설명을 못 보고 엉뚱한 스킬을 고를 수 있어요."
    echo "    이럴 땐 /vibe-start 처럼 이름으로 부르거나, 안 쓰는 스킬을 정리하세요."
  fi
}

installed_dirs() {  # 설치된 폴더마다 한 줄: "<폴더>|<도구들>" (codex/antigravity/grok은 프로젝트 폴더를 같이 씀)
  local t d seen="" names
  for t in $TOOLS; do
    d="$(dest "$t")"; [ -n "$d" ] && [ -d "$d/vibe-start" ] || continue
    case " $seen " in *" $d "*) continue ;; esac
    seen="$seen $d"; names=""
    for u in $TOOLS; do [ "$(dest "$u")" = "$d" ] && names="${names:+${names}/}$u"; done
    echo "$d|$names"
  done
}

show_version() {
  echo "저장소: v$VERSION"
  local d names v
  installed_dirs | while IFS='|' read -r d names; do
    v="$(installed_version "$d")"
    printf -- "- %s: v%s%s%s\n" "$names" "${v:-0.2 이하}" \
      "$([ -L "$d/vibe-start" ] && echo ' (링크)')" \
      "$([ "$v" != "$VERSION" ] && [ ! -L "$d/vibe-start" ] && echo ' → ./install.sh update 필요')"
  done
}

setup_update_check() {  # 새 버전 확인 스크립트를 도구와 상관없는 고정 위치에 연결 (vibe-start가 부른다)
  local state="${GROWIT_VIBE_STATE:-$HOME/.growit-vibe}"
  mkdir -p "$state"; ln -sf "$ROOT/bin/update-check" "$state/update-check.$$" && mv -f "$state/update-check.$$" "$state/update-check"  # 동시에 여러 번 설치해도 안전하게
  # 링크 설치는 저장소를 직접 고치는 사람용이라 업데이트 알림을 끈다
  if [ -n "$1" ]; then "$state/update-check" --off; fi
}

case "$CMD" in
  claude|codex|antigravity|grok|hermes) install_one "$CMD" "$LINK"; setup_update_check "$LINK"; [ "$SCOPE" = "--project" ] || crowd_check "$CMD" ;;
  all) for t in $TOOLS; do install_one "$t" "$LINK"; [ "$SCOPE" = "--project" ] || crowd_check "$t"; done; setup_update_check "$LINK" ;;
  --version|version) show_version; exit 0 ;;
  update)
    if [ -d "$ROOT/.git" ]; then
      echo "최신 버전 받는 중…"
      git -C "$ROOT" pull --ff-only || {
        echo "최신 버전을 받지 못했어요(인터넷 연결, GitHub 로그인, 이 폴더에서 직접 고친 파일을 확인하세요). 설치는 바꾸지 않았습니다."; exit 1; }
    fi
    exec "$ROOT/install.sh" _reinstall $SCOPE ;;  # 새로 받은 install.sh로 이어서 실행
  _reinstall)
    list="$(installed_dirs)"
    [ -n "$list" ] || { echo "설치된 곳이 없습니다. 먼저 ./install.sh <도구> 로 설치하세요."; exit 1; }
    while IFS='|' read -r d names; do
      install_one "${names%%/*}" "$([ -L "$d/vibe-start" ] && echo 1)"  # 링크였으면 링크로 유지
    done <<< "$list"
    setup_update_check "" ;;
  *) sed -n '2,7p' "$0" | sed 's/^# \{0,1\}//'; exit 1 ;;
esac
echo "완료(v$VERSION). 사용 중인 도구를 새로 시작하면 스킬이 보입니다."
