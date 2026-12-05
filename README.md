# Growit Vibe Skills

비개발자도 AI 코딩 도구로 **실제로 돌아가는 프로덕트**를 만들 수 있게 돕는 스킬 7개.
Claude Code · Codex · Antigravity · Grok Build · Hermes에서 같은 파일로 작동합니다([Agent Skills 표준](https://agentskills.io)).

[superpowers](https://github.com/obra/superpowers)의 좋은 습관(코드 전에 생각하기, 완료 전 확인, 원인부터 찾는 디버깅)은 살리고, 모든 작업에 긴 절차를 강제하는 부분은 뺐습니다. 스킬은 필요할 때만 불러지고, 작은 일은 바로 처리합니다.

## 스킬

| 스킬 | 언제 | 주차 |
|---|---|---|
| `vibe-start` | 아이디어를 1페이지 스펙으로 | 1 |
| `vibe-plan` | 스펙을 작업 목록으로 | 1 |
| `vibe-build` | 한 번에 기능 하나 만들고 확인·저장 | 1 |
| `vibe-check` | "다 됐다" 전에 실제로 확인 | 2 |
| `vibe-fix` | 오류를 원인부터 고치기 | 2 |
| `vibe-review` | 바뀐 내용 설명 + 비밀키·권한 점검 | 3 |
| `vibe-ship` | 배포하고 실제 주소에서 확인 | 3 |

## 설치

```bash
git clone https://github.com/toshiya01/growit-vibe-skills.git
cd growit-vibe-skills
./install.sh claude        # 또는 codex / antigravity / grok / hermes / all
```

프로젝트 하나에만 넣으려면 그 프로젝트 폴더에서 `경로/install.sh claude --project`.

| 도구 | 전역 설치 위치 | 프로젝트 설치 위치 |
|---|---|---|
| Claude Code | `~/.claude/skills/` | `.claude/skills/` |
| Codex | `~/.agents/skills/` | `.agents/skills/` |
| Antigravity | `~/.gemini/config/skills/` | `.agents/skills/` |
| Grok Build | `~/.grok/skills/` | `.agents/skills/` |
| Hermes | `~/.hermes/skills/growit-vibe/` | — |

설치 후 도구를 다시 시작하세요. "할 일 앱을 만들고 싶어"처럼 말하면 `vibe-start`가 시작됩니다. `/vibe-build`처럼 이름으로 직접 부를 수도 있습니다(도구마다 다름).

> 다른 기획·브레인스토밍 스킬이 이미 설치돼 있으면 AI가 그쪽을 고를 수 있습니다. 이럴 땐 `/vibe-start`처럼 이름으로 직접 부르세요.

## 라이선스
MIT
