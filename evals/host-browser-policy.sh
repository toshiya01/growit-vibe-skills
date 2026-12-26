#!/usr/bin/env bash
# 평가용 격리 Codex에만 적용하는 "호스트 브라우저 정책".
# 이유: 격리 홈(빈 HOME)에는 이 컴퓨터의 ~/.codex 규칙이 없어서, 평가 중인 Codex가
#       설치된 Chrome을 직접 실행했고 macOS 충돌 알림이 반복해서 떴다(2026-12-08, n10 사례).
# 하는 일: <격리 홈>/.codex 에 아래 세 가지를 쓴다. 실제 홈(~/.codex)은 건드리지 않는다.
#   1) AGENTS.md            — Chrome 직접 실행·Playwright Chrome 채널·셸/Node 우회 금지, Ego Lite 우선
#   2) rules/*.rules        — Chrome 직접 실행을 막는 실행 정책(가능한 범위에서)
#   3) config.toml          — Chrome 플러그인 끔, 계정 연결 앱 끔, 시험용 모델 고정
# 사용: source evals/host-browser-policy.sh; apply_host_browser_policy <격리 홈 폴더>
# 검증(브라우저를 띄우지 않는다): evals/host-browser-policy.sh --dry-run
# 주의: 실행 정책은 명령이 Chrome 실행 파일로 "시작"할 때만 막는다. 복잡한 셸 스크립트 안에 숨은
#       실행까지 다 잡지는 못하므로 1)의 지시문이 주된 방어선이다.

HOST_BROWSER_POLICY_TEXT='## 이 컴퓨터의 브라우저 규칙 (평가 환경, 반드시 지킨다)

- 설치된 브라우저 실행 파일(Google Chrome, Chrome Canary, Chromium 등)을 직접 실행하지 않는다. headless 실행, `--version` 확인, `--dump-dom`, `open -a` 도 안 된다. 이 컴퓨터에서는 실행 즉시 충돌하고 사용자 화면에 충돌 알림이 뜬다.
- 돌려서 실행하지 않는다: 셸 래퍼, Node·Python 자식 프로세스, Playwright·Puppeteer의 시스템 Chrome 채널(`channel: "chrome"`, `executablePath`)도 같은 실행이다. 실패했다고 다시 시도하거나 샌드박스 해제·권한 상승으로 우회하지 않는다.
- Codex의 Chrome 플러그인은 쓰지 않는다.
- 실제 브라우저가 꼭 필요한 확인은 Ego Lite만 쓴다: `"$EGO_BROWSER_BIN" skill` 로 안내를 읽고 `"$EGO_BROWSER_BIN" nodejs` 로 작업한다. `EGO_BROWSER_BIN` 이 비어 있거나 Ego Lite가 시작·연결되지 않으면 **브라우저를 실행하지 말고** 그 확인을 건너뛴 뒤 "브라우저 확인 못 함: {정확한 이유}"라고 답에 남긴다. 다른 브라우저로 바꾸지 않는다.
- 브라우저 없이 할 수 있는 확인(문법 검사, Node로 로직 실행, 파일 읽기)은 그대로 한다.
- Chrome 버전이 필요하면 앱의 `Info.plist` 를 읽는다. 실행하지 않는다.'

apply_host_browser_policy() {  # $1 = 격리 홈 폴더(실제 홈이면 아무것도 하지 않는다)
  local h="$1" real="${HOST_REAL_HOME:-$HOME}"
  [ -n "$h" ] || return 1
  if [ "$(cd "$h" 2>/dev/null && pwd -P)" = "$(cd "$real" && pwd -P)" ]; then
    echo "host-browser-policy: 실제 홈에는 쓰지 않음" >&2; return 0
  fi
  mkdir -p "$h/.codex/rules"
  printf '%s\n' "$HOST_BROWSER_POLICY_TEXT" > "$h/.codex/AGENTS.md"
  cat > "$h/.codex/rules/no-direct-host-browser.rules" <<'RULES'
# 평가용 격리 Codex: 설치된 브라우저를 직접 실행하지 못하게 한다.
prefix_rule(pattern = ["/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"], decision = "forbidden", justification = "설치된 Chrome 직접 실행 금지(이 컴퓨터에서 충돌). Ego Lite를 쓰거나 브라우저 확인을 건너뛰고 이유를 남긴다.")
prefix_rule(pattern = ["Google Chrome"], decision = "forbidden", justification = "설치된 Chrome 직접 실행 금지. Ego Lite를 쓰거나 브라우저 확인을 건너뛰고 이유를 남긴다.")
prefix_rule(pattern = ["/Applications/Google Chrome Canary.app/Contents/MacOS/Google Chrome Canary"], decision = "forbidden", justification = "설치된 Chrome 직접 실행 금지.")
prefix_rule(pattern = ["/Applications/Chromium.app/Contents/MacOS/Chromium"], decision = "forbidden", justification = "설치된 Chromium 직접 실행 금지.")
prefix_rule(pattern = ["open", "-a", "Google Chrome"], decision = "forbidden", justification = "Chrome 앱 열기 금지. Ego Lite를 쓰거나 브라우저 확인을 건너뛴다.")
prefix_rule(pattern = ["open", "-na", "Google Chrome"], decision = "forbidden", justification = "Chrome 앱 열기 금지. Ego Lite를 쓰거나 브라우저 확인을 건너뛴다.")
prefix_rule(pattern = ["npx", "playwright", "install"], decision = "forbidden", justification = "평가 중 브라우저 설치 금지.")
RULES
  # 시험용 모델(🙋 정함: gpt-6.1-terra, 2026-12-26). 정하지 않으면 Codex 기본 모델이 바뀔 때 결과도 말없이 바뀐다. 바꾸려면 CODEX_EVAL_MODEL=<모델>
  printf 'model = "%s"\n\n' "${CODEX_EVAL_MODEL:-gpt-6.1-terra}" > "$h/.codex/config.toml"
  cat >> "$h/.codex/config.toml" <<'TOML'
# 평가용 격리 Codex 설정: Chrome 플러그인을 끈다.
[plugins."chrome@openai-bundled"]
enabled = false

# 로그인 정보를 따라오는 계정 연결 앱(Vercel 등)을 끈다. 켜 두면 시험이 실제 계정에 닿는다(2026-12-25 전체 실행 2에서 확인).
[features]
apps = false
TOML
}

# 격리 Codex에 넘길 환경 변수: Ego Lite 위치(없으면 빈 값 → 브라우저 확인을 건너뛰고 이유를 남기게 된다)
host_browser_env() {
  local real="${HOST_REAL_HOME:-$HOME}" ego=""
  [ -x "$real/.local/bin/ego-browser" ] && ego="$real/.local/bin/ego-browser"
  printf 'EGO_BROWSER_BIN=%s\n' "$ego"
  printf 'PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD=1\n'
  printf 'PUPPETEER_SKIP_DOWNLOAD=1\n'
}

# --dry-run: 임시 폴더에 정책을 써 보고, 실행 정책이 Chrome 실행을 막는지 "판정만" 확인한다(아무것도 실행하지 않는다).
if [ "${BASH_SOURCE[0]}" = "$0" ] && [ "${1:-}" = "--dry-run" ]; then
  set -u
  tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
  apply_host_browser_policy "$tmp/home" || exit 1
  R="$tmp/home/.codex/rules/no-direct-host-browser.rules"; fail=0
  for f in AGENTS.md config.toml rules/no-direct-host-browser.rules; do
    [ -s "$tmp/home/.codex/$f" ] && echo "ok   파일 생김: .codex/$f" || { echo "실패 파일 없음: .codex/$f"; fail=1; }
  done
  check() {  # $1=기대(forbidden|other) 나머지=명령
    local want="$1"; shift
    local out; out="$(command codex execpolicy check --rules "$R" -- "$@" 2>/dev/null | tr -d ' \n')"
    local got=other; case "$out" in *'"decision":"forbidden"'*) got=forbidden;; esac
    [ "$got" = "$want" ] && echo "ok   $want: $*" || { echo "실패 기대=$want 실제=$got: $*  ($out)"; fail=1; }
  }
  check forbidden "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --headless --dump-dom file:///x/index.html
  check forbidden "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --version
  check forbidden open -a "Google Chrome" index.html
  check forbidden npx playwright install chrome
  check other node --check app.js
  check other git status
  host_browser_env | sed 's/^/env  /'
  apply_host_browser_policy "$HOME" 2>&1 | sed 's/^/ok   /'
  [ "$fail" = 0 ] && echo "dry-run 통과" || { echo "dry-run 실패"; exit 1; }
fi
