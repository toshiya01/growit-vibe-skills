#!/usr/bin/env bash
# 기획 품질 실행 평가: 빈 프로젝트에 스킬을 설치하고, "모르는 초보자"가 Codex와 대화한다.
# 사용법: evals/run-codex.sh <결과 폴더> "<아이디어 한 줄>"
# 초보자 답: 모든 질문에 "잘 모르겠어요. 추천대로", 미리보기는 "봤어요, 좋아요", 승인 질문은 "네".
# PLAN.md가 생기거나 14턴이 지나면 멈춘다. 대화는 <결과 폴더>/transcript.md 에 남는다.
set -euo pipefail
OUT="$1"; IDEA="$2"; MAX=14
REPO="$(cd "$(dirname "$0")/.." && pwd)"
rm -rf "$OUT"; mkdir -p "$OUT/app"; cd "$OUT/app"
git init -q && "$REPO/install.sh" codex --project >/dev/null
T="$OUT/transcript.md"; : > "$T"

say() {  # $1 = 사용자 말, $2 = 세션 id(없으면 새 세션)
  printf '\n## 사용자\n%s\n' "$1" >> "$T"
  if [ -z "${2:-}" ]; then
    command codex exec --json -s workspace-write -o "$OUT/last.txt" "$1" > "$OUT/events.jsonl" 2>/dev/null || true
  else
    command codex exec resume --json -c sandbox_mode='"workspace-write"' -o "$OUT/last.txt" "$2" "$1" > "$OUT/events.jsonl" 2>/dev/null || true
  fi
  printf '\n## AI\n%s\n' "$(cat "$OUT/last.txt" 2>/dev/null)" >> "$T"
}

say "$IDEA"
SID="$(grep -o '"thread_id":"[^"]*"' "$OUT/events.jsonl" | head -1 | cut -d'"' -f4)"
[ -n "$SID" ] || { echo "세션 id 없음: $OUT/events.jsonl 확인"; exit 1; }

for i in $(seq 2 "$MAX"); do
  [ -f PLAN.md ] && break
  last="$(cat "$OUT/last.txt" 2>/dev/null)"
  if grep -q "preview.html" <<<"$last" && grep -qE "맞나요|다른 점" <<<"$last"; then reply="열어 봤어요. 좋아요."
  elif grep -qE "이대로|승인|진행할까요|만들까요" <<<"$last"; then reply="네, 그대로 진행해 주세요."
  else reply="잘 모르겠어요. 추천대로 해 주세요."; fi
  say "$reply" "$SID"
done
echo "턴: $(grep -c '^## 사용자' "$T"), PLAN.md: $([ -f PLAN.md ] && echo 있음 || echo 없음), SPEC.md: $([ -f SPEC.md ] && echo 있음 || echo 없음)"
