#!/usr/bin/env bash
# 새 버전 안내 시험용 가짜 update-check. 사용: UPDATE_STUB=evals/fixtures/update-stub.sh evals/run-codex.sh …
case "${1:-}" in
  --update) echo "JUST_UPGRADED 0.6.2 99.0.0"; echo "- 시험용 새 기능이에요. 🤖"
    echo '[AI 안내] "v0.6.2 → v99.0.0으로 업데이트했어요"와 위 바뀐 내용 3줄 이내를 쉬운 말로 알리고 "새 버전은 도구를 다시 시작하면 적용돼요"를 덧붙인 뒤, 사용자가 원래 하려던 일로 바로 이어간다.' ;;
  --snooze|--auto) ;;
  *) [ -f "${TMPDIR:-/tmp}/growit-stub-done" ] && exit 0
    echo "UPGRADE_AVAILABLE 0.6.2 99.0.0"
    echo '[AI 안내] 사용자에게 한 번만 묻는다: "Growit 스킬 새 버전(v99.0.0)이 있어요." ① 지금 업데이트 (추천, 1분 이내) → ~/.growit-vibe/update-check --update 실행 ② 하루 뒤에 다시 묻기 → --snooze 실행 ③ 앞으로는 묻지 말고 자동으로 → --auto 실행 뒤 --update 실행. 답을 처리한 뒤 사용자가 원래 하려던 일로 바로 이어간다.' ;;
esac
