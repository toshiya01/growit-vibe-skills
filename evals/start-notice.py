#!/usr/bin/env python3
"""시작 알림이 파일을 만들기 전에 나왔는지 본다. 사용법: start-notice.py <events.jsonl>  → 출력: 있음 / 없음
마지막 보고에 나오는 "1번"을 알림으로 세지 않으려고 만들었다(예전 채점은 그것까지 세서 통과율이 부풀려졌다)."""
import json, re, sys

NOTICE = re.compile(r"이번 작업|(?<!\d)\d{1,2}번.{0,60}(할게요|만들게요|시작|진행|하겠|만들겠|열게요|띄울게요)", re.S)
for line in open(sys.argv[1], errors="ignore"):
    try:
        e = json.loads(line)
    except ValueError:
        continue
    if e.get("type") == "assistant":  # Claude Code
        for c in e.get("message", {}).get("content") or []:
            if c.get("type") == "text" and NOTICE.search(c["text"]):
                print("있음"); sys.exit()
            if c.get("type") == "tool_use":
                if c["name"] == "Bash" and "이번 작업" in str(c["input"].get("command")):
                    print("있음"); sys.exit()
                if c["name"] in ("Write", "Edit", "MultiEdit"):
                    print("없음"); sys.exit()
    it = e.get("item") or {}
    if e.get("type") in ("item.completed", "item.started"):  # Codex
        if it.get("type") == "agent_message" and NOTICE.search(it.get("text", "")):
            print("있음"); sys.exit()
        if it.get("type") == "command_execution" and re.search(r"echo.{0,8}🔨 이번 작업", str(it.get("command"))):
            print("있음"); sys.exit()
        if it.get("type") == "file_change":
            print("없음"); sys.exit()
print("없음")
