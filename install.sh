#!/usr/bin/env bash
# Growit Vibe Skills 설치: ./install.sh <claude|codex|antigravity|grok|hermes|all> [--project]
# --project: 현재 폴더(프로젝트)에만 설치. 없으면 내 컴퓨터 전체(전역)에 설치.
set -euo pipefail
SRC="$(cd "$(dirname "$0")" && pwd)/skills"
TOOL="${1:-}"; SCOPE="${2:-}"
RETIRED="vibe-plan"  # v0.2에서 vibe-start로 합쳐짐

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

install_one() {
  local d; d="$(dest "$1")"
  if [ -z "$d" ]; then echo "- $1: 프로젝트 설치 미지원 (--project 없이 다시 실행)"; return; fi
  mkdir -p "$d"
  for old in $RETIRED; do rm -rf "${d:?}/$old"; done  # 예전 버전에서 합쳐진 스킬 정리
  for s in "$SRC"/*/; do
    n="$(basename "$s")"
    rm -rf "${d:?}/$n"; cp -R "$s" "$d/$n"
  done
  echo "- $1: $d 에 $(ls -d "$SRC"/*/ | wc -l | tr -d ' ')개 설치"
}

case "$TOOL" in
  claude|codex|antigravity|grok|hermes) install_one "$TOOL" ;;
  all) for t in claude codex antigravity grok hermes; do install_one "$t"; done ;;
  *) echo "사용법: ./install.sh <claude|codex|antigravity|grok|hermes|all> [--project]"; exit 1 ;;
esac
echo "완료. 사용 중인 도구를 새로 시작하면 스킬이 보입니다."
