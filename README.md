# Growit Vibe Skills

비개발자도 AI 코딩 도구로 **실제로 돌아가는 프로덕트**를 만들 수 있게 돕는 스킬 6개.
Claude Code · Codex · Antigravity · Grok Build · Hermes에서 같은 파일로 작동합니다([Agent Skills 표준](https://agentskills.io)).

[superpowers](https://github.com/obra/superpowers)의 좋은 습관(코드 전에 생각하기, 완료 전 확인, 원인부터 찾는 디버깅)은 살리고, 모든 작업에 긴 절차를 강제하는 부분은 뺐습니다. 스킬은 필요할 때만 불러지고, 작은 일은 바로 처리합니다.

## 스킬

> 처음이라면 👉 **[처음 쓰는 사람을 위한 안내 (스킬별 설명과 대화 예시)](docs/GUIDE.md)**

| 스킬 | 쉽게 말하면 | 이렇게 말하세요 | 주차 |
|---|---|---|---|
| `vibe-start` | 아이디어를 **기획서와 작업 순서**로 정리해요. 하던 일 이어하기도 여기서. | "○○ 앱을 만들고 싶어", "어디까지 했지?" | 1 |
| `vibe-build` | 작업을 **하나씩** 만들고, 켜서 확인한 뒤 저장해요. | "1번 작업 해줘", "다음 작업 해줘" | 1 |
| `vibe-check` | "다 됐다" 전에 **실제로 눌러 보고** 통과/실패 표를 보여 줘요. | "확인해줘", "다 됐어?" | 2 |
| `vibe-fix` | 에러를 **원인부터** 찾아 고치고, 망가지면 **잘 되던 때로 되돌려요.** | "에러 나", "되돌려줘" | 2 |
| `vibe-review` | 바뀐 점을 쉬운 말로 설명하고, **비밀키·개인정보** 같은 위험을 점검해요. | "공개해도 돼?", "안전해?" | 3 |
| `vibe-ship` | 앱을 **인터넷에 올려 링크**를 만들고, 그 링크에서도 되는지 확인해요. | "배포해줘", "링크 만들어줘" | 3 |

### 전체 흐름

```
💡 "만들고 싶어" ─▶ vibe-start ─▶ vibe-build (반복) ─▶ vibe-check ─▶ vibe-review ─▶ vibe-ship ─▶ 🔗 링크
                    기획·순서      하나씩 만들기          확인           안전 점검        인터넷에 올리기
                         문제가 생기면 언제든 ─▶ vibe-fix
```

스킬 이름을 외울 필요는 없습니다. 각 단계가 끝날 때 **다음에 할 말**을 알려 줍니다. 다음 날 다시 열면 "어디까지 했지?"라고 말하세요.

**이런 점이 다릅니다**
- **질문은 한 번에 하나씩**, 보기와 추천 답을 함께. 모르면 "추천대로"라고만 해도 됩니다. AI가 대신 정한 것은 따로 모아 확인받습니다. (기획 품질 기준: [`evals/planning-rubric.md`](evals/planning-rubric.md))
- **돈이 드는 기능은 먼저 묻습니다.** 무료 대안과 차선책을 함께 보여 줍니다.
- **서비스 설정은 AI가 직접** 브라우저를 조작해서 합니다. 사용자는 로그인·결제·약관 동의만 하면 됩니다. (화면 조작이 없는 도구에서는 버튼 이름까지 적은 단계별 안내로 대신합니다.)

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

## 업데이트

```bash
cd growit-vibe-skills
./install.sh update          # 최신 버전 받기 + 설치된 모든 도구에 다시 설치
./install.sh --version       # 저장소 버전과 설치된 버전 비교
```

- 설치된 스킬 파일을 직접 고쳤다면, 덮어쓰기 전에 `~/.growit-vibe-backup/`에 자동 백업합니다.
- 다른 스킬에 합쳐진 예전 스킬(예: v0.1의 `vibe-plan`)은 자동으로 지워집니다.
- 프로젝트 설치는 그 프로젝트 폴더에서 `경로/install.sh update --project`.
- 업데이트 후 도구를 다시 시작하세요.

**스킬을 고치는 사람이라면** `./install.sh claude --link`로 복사 대신 링크를 거세요. 저장소 파일을 고치거나 `git pull`만 하면 바로 반영됩니다.

## 라이선스
MIT
