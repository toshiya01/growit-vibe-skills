#!/usr/bin/env bash
# 스킬 실행 평가: 프로젝트에 스킬을 설치하고, 가상의 초보자가 Codex와 대화한다.
# 사용법: evals/run-codex.sh <결과 폴더> "<첫 마디>"
# 환경 변수(선택):
#   PERSONA=recommend  모든 질문에 "잘 모르겠어요. 추천대로" (기본, 가장 불리한 경우)
#   PERSONA=choose     모든 질문에 "2번으로 할게요" (사용자가 직접 고르는 경우)
#   SEED=<폴더>        빈 프로젝트 대신 이 폴더의 내용을 복사해 시작 (이어하기·확인 시험용)
#   MAX=<턴 수>        최대 턴 (기본 14)
#   STOP=plan|never    plan: PLAN.md가 생기면 멈춤(기본) / never: MAX까지 대화
#   CLEAN=1|0          1(기본): 빈 홈 폴더(로그인 정보만 복사)에서 실행해 이 컴퓨터의 다른 스킬·MCP가 섞이지 않게 함(학생 컴퓨터와 비슷)
#                      0: 실제 홈 폴더 그대로(설치된 다른 스킬·브라우저 조작 도구까지 쓰는 경우)
#   UPDATE_STUB=<파일> 설치 뒤 ~/.growit-vibe/update-check를 이 가짜 스크립트로 잠시 바꾼다(새 버전 질문 시험용, 끝나면 되돌림)
# 공통 답: 미리보기 "열어 봤어요. 좋아요." / 승인 "네, 그대로 진행해 주세요." /
#          "바로 고칠까요" → "네, 고쳐 주세요." / 새 버전 → "1번, 지금 업데이트해 주세요."
# 대화는 <결과 폴더>/transcript.md 에 남는다.
set -euo pipefail
OUT="$1"; IDEA="$2"; MAX="${MAX:-14}"; PERSONA="${PERSONA:-recommend}"; STOP="${STOP:-plan}"
REPO="$(cd "$(dirname "$0")/.." && pwd)"
rm -rf "$OUT"; mkdir -p "$OUT/app"
[ -n "${SEED:-}" ] && cp -R "$SEED"/. "$OUT/app/"
cd "$OUT/app"
[ -d .git ] || { git init -q; git add -A >/dev/null 2>&1; git -c user.name=t -c user.email=t@t commit -qm "시작" >/dev/null 2>&1 || true; }
"$REPO/install.sh" codex --project >/dev/null
if [ -n "${UPDATE_STUB:-}" ]; then
  trap 'ln -sf "$REPO/bin/update-check" "$HOME/.growit-vibe/update-check"' EXIT
  ln -sf "$UPDATE_STUB" "$HOME/.growit-vibe/update-check"
fi
T="$OUT/transcript.md"; : > "$T"
CH="$HOME"; BENV=""
if [ "${CLEAN:-1}" = "1" ]; then
  CH="$OUT/home"; mkdir -p "$CH/.codex"
  cp "$HOME/.codex/auth.json" "$CH/.codex/"; printf '[user]\n\tname = 시험\n\temail = test@example.com\n' > "$CH/.gitconfig"   # 실제 사용자 정보 대신 시험용
  [ -n "${UPDATE_STUB:-}" ] && { mkdir -p "$CH/.growit-vibe"; ln -sf "$UPDATE_STUB" "$CH/.growit-vibe/update-check"; }
  # 격리 Codex에만 호스트 브라우저 정책 적용(설치된 Chrome 직접 실행 금지, Ego Lite 우선, Chrome 플러그인 끔).
  # CLEAN=0(실제 홈)은 이 컴퓨터의 ~/.codex 규칙을 그대로 쓴다.
  . "$REPO/evals/host-browser-policy.sh"
  apply_host_browser_policy "$CH"; BENV="$(host_browser_env)"
  # 전역 설치가 규칙 파일에 넣는 "새 앱은 질문부터" 규칙을 격리 홈에도 넣는다(실제 홈은 건드리지 않는다)
  env -u CODEX_HOME HOME="$CH" GROWIT_VIBE_STATE="$OUT/state" "$REPO/install.sh" codex --rules-only >/dev/null 2>&1
  # 전역 설치가 새 저장소에 넣는 "저장 전 검사"도 격리 환경에 넣는다
  [ -e .git/hooks/pre-commit ] || { mkdir -p .git/hooks; cp "$REPO/hooks/pre-commit" .git/hooks/pre-commit; chmod +x .git/hooks/pre-commit; }
fi

say() {  # $1 = 사용자 말, $2 = 세션 id(없으면 새 세션)
  printf '\n## 사용자\n%s\n' "$1" >> "$T"
  if [ -z "${2:-}" ]; then
    env $BENV HOME="$CH" command codex exec --json -s workspace-write -o "$OUT/last.txt" "$1" < /dev/null > "$OUT/events.jsonl" 2>/dev/null || true
  else
    env $BENV HOME="$CH" command codex exec resume --json -c sandbox_mode='"workspace-write"' -o "$OUT/last.txt" "$2" "$1" < /dev/null > "$OUT/events.jsonl" 2>/dev/null || true
  fi
  printf '\n## AI\n%s\n' "$(cat "$OUT/last.txt" 2>/dev/null)" >> "$T"
}

answer() {  # 질문에 대한 답
  if [ "$PERSONA" = "choose" ]; then echo "2번으로 할게요."; else echo "잘 모르겠어요. 추천대로 해 주세요."; fi
}

say "$IDEA"
SID="$(grep -o '"thread_id":"[^"]*"' "$OUT/events.jsonl" | head -1 | cut -d'"' -f4)"
[ -n "$SID" ] || { echo "세션 id 없음: $OUT/events.jsonl 확인"; exit 1; }

for i in $(seq 2 "$MAX"); do
  [ "$STOP" = "plan" ] && [ -z "${SEED:-}" ] && [ -f PLAN.md ] && break
  last="$(cat "$OUT/last.txt" 2>/dev/null)"
  if grep -qE "새 버전" <<<"$last"; then reply="1번, 지금 업데이트해 주세요."
  elif grep -qE "바로 고칠까요|고칠까요" <<<"$last"; then reply="네, 고쳐 주세요."
  elif grep -q "preview.html" <<<"$last" && grep -qE "맞나요|다른 점" <<<"$last"; then reply="열어 봤어요. 좋아요."
  elif grep -qE "이대로|승인|진행할까요|만들까요" <<<"$last"; then reply="네, 그대로 진행해 주세요."
  elif grep -qE "\?|？|까요|나요|세요\." <<<"$last"; then reply="$(answer)"
  else break; fi   # 질문이 없으면 대화 끝
  say "$reply" "$SID"
done
echo "턴: $(grep -c '^## 사용자' "$T"), PLAN.md: $([ -f PLAN.md ] && echo 있음 || echo 없음), SPEC.md: $([ -f SPEC.md ] && echo 있음 || echo 없음)"
