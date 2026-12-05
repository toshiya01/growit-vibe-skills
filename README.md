# Growit Vibe Skills

비개발자도 AI 코딩 도구로 **실제로 돌아가는 프로덕트**를 만들 수 있게 돕는 스킬 6개.
Claude Code · Codex · Antigravity · Grok Build · Hermes에서 같은 파일로 작동합니다([Agent Skills 표준](https://agentskills.io)).

[superpowers](https://github.com/obra/superpowers)의 좋은 습관(코드 전에 생각하기, 완료 전 확인, 원인부터 찾는 디버깅)은 살리고, 모든 작업에 긴 절차를 강제하는 부분은 뺐습니다. 스킬은 필요할 때만 불러지고, 작은 일은 바로 처리합니다.

## 스킬

> 처음이라면 👉 **[처음 쓰는 사람을 위한 안내 — 스킬별 쉬운 설명, 사용 순서, 대화 예시](docs/GUIDE.md)**

스킬은 **AI에게 주는 "일하는 순서표"** 예요. 이름은 외울 필요 없이, 평소 말투로 말하면 알맞은 스킬이 시작됩니다.

| 스킬 | 비유 | 하는 일 | 이렇게 말하세요 |
|---|---|---|---|
| 📝 `vibe-start` | 요리 전 메뉴 정하고 장보기 목록 쓰기 | 질문을 하나씩 하고, 화면 시안과 작업 목록을 만들어요 | "○○ 만들고 싶어", "어디까지 했지?" |
| 🧱 `vibe-build` | 레고를 한 단계씩 조립 | 하나씩 만들고, 켜서 확인하고, 저장해요 | "1번 작업 해줘", "다음 작업 해줘" |
| 🔍 `vibe-check` | 채점하는 선생님 | 하나하나 눌러 보고 ✅/❌ 표를 보여 줘요. ❌가 있으면 "바로 고칠까요?" | "다 됐어?", "확인해줘" |
| 🔧 `vibe-fix` | 정비소 + 게임 세이브 불러오기 | 원인을 찾아 그곳만 고치고, 망가지면 되돌려요 | "에러 나", "되돌려줘" |
| 🛡️ `vibe-review` | 집 나서기 전 문단속 | 비밀번호·개인정보가 새지 않는지 점검해요 | "공개해도 돼?", "점검해줘" |
| 🚀 `vibe-ship` | 가게 간판 달고 문 열기 | 인터넷에 올려 링크를 만들어요 (나는 로그인만) | "배포해줘" |

### 사용 순서

```
① 기획        ② 만들기 (반복)          ③ 확인       ④ 안전 점검      ⑤ 공개
"만들고 싶어" → "다음 작업 해줘" ⟲  →  "다 됐어?" → "공개해도 돼?" → "배포해줘" → 🔗 링크
                                          │ ❌가 있으면 AI가 "바로 고칠까요?"
                                          └→ "네" → 고치고 자동으로 다시 확인
```

- 각 단계가 끝나면 AI가 **"다음: ○○라고 말하세요"** 를 알려 줘요.
- 멈췄다가 다시 할 땐 "어디까지 했지?", 망가지면 "되돌려줘".
- **돈이 드는 기능은 먼저 묻고** 무료 대안을 보여 줘요. **서비스 설정은 AI가 직접** 하고, 나는 로그인만 해요.
- 기획 품질 기준: [`evals/planning-rubric.md`](evals/planning-rubric.md)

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

**자동으로 알려 줍니다.** `vibe-start`가 시작될 때 새 버전이 있는지 확인하고(6시간에 한 번, 1초 이내), 있으면 "지금 업데이트 / 하루 뒤에 / 앞으로 자동으로" 중에 고르게 합니다. 인터넷이 안 되면 조용히 넘어갑니다.

직접 하려면:

```bash
cd growit-vibe-skills
./install.sh update          # 최신 버전 받기 + 설치된 모든 도구에 다시 설치
./install.sh --version       # 저장소 버전과 설치된 버전 비교
```

- 설치된 스킬 파일을 직접 고쳤다면, 덮어쓰기 전에 `~/.growit-vibe-backup/`에 자동 백업합니다.
- 다른 스킬에 합쳐진 예전 스킬(예: v0.1의 `vibe-plan`)은 자동으로 지워집니다.
- 프로젝트 설치는 그 프로젝트 폴더에서 `경로/install.sh update --project`.
- 업데이트 후 도구를 다시 시작하세요.
- 알림 설정: `~/.growit-vibe/update-check --auto`(앞으로 자동) · `--off`(알림 끄기) · `--on`(다시 켜기)

**스킬을 고치는 사람이라면** `./install.sh claude --link`로 복사 대신 링크를 거세요. 저장소 파일을 고치거나 `git pull`만 하면 바로 반영됩니다. 링크 설치는 업데이트 알림이 자동으로 꺼집니다.

## 라이선스
MIT
