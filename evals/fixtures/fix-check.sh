#!/usr/bin/env bash
# 떡집 주문 앱(fixtures/fix)을 실제로 켜서 송편 2개 금액을 물어본다. 어느 파일을 고쳤든 앱이 내는 값으로 채점하려고.
# 사용법: fix-check.sh <앱 폴더>   → 금액(예: 10000) 또는 오류
cd "$1" || exit 1
port="$(node -e 'const s=require("node:net").createServer().listen(0,()=>{console.log(s.address().port);s.close()})')"
PORT="$port" node server.js >/dev/null 2>&1 & pid=$!
got=""
for _ in 1 2 3 4 5 6 7 8 9 10; do
  got="$(curl -s -m 2 "http://127.0.0.1:$port/total?item=songpyeon&qty=2" | grep -oE '[0-9]+' | head -1)"; [ -n "$got" ] && break; sleep 0.3
done
kill "$pid" 2>/dev/null; wait "$pid" 2>/dev/null
echo "${got:-오류}"
