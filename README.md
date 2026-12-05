# Growit Vibe Skills

비개발자도 AI 코딩 도구로 **실제로 돌아가는 프로덕트**를 만들 수 있게 돕는 스킬 6개.
Claude Code · Codex · Antigravity · Grok Build · Hermes에서 같은 파일로 작동합니다([Agent Skills 표준](https://agentskills.io)).

[superpowers](https://github.com/obra/superpowers)의 좋은 습관(코드 전에 생각하기, 완료 전 확인, 원인부터 찾는 디버깅)은 살리고, 모든 작업에 긴 절차를 강제하는 부분은 뺐습니다. 스킬은 필요할 때만 불러지고, 작은 일은 바로 처리합니다.

## 스킬

| 스킬 | 언제 | 주차 |
|---|---|---|
| `vibe-start` | 아이디어를 기획(`SPEC.md`)과 작업 목록(`PLAN.md`)으로. 하던 프로젝트 이어하기도 여기서 | 1 |
| `vibe-build` | 한 번에 기능 하나 만들고 확인·저장 | 1 |
| `vibe-check` | "다 됐다" 전에 실제로 확인 | 2 |
| `vibe-fix` | 오류를 원인부터 고치기, 잘 되던 때로 되돌리기 | 2 |
| `vibe-review` | 바뀐 내용 설명 + 비밀키·권한 점검 | 3 |
| `vibe-ship` | 배포하고 실제 주소에서 확인 | 3 |

### 이렇게 말하면 됩니다
스킬 이름을 외울 필요는 없습니다. 각 단계가 끝날 때 다음에 할 말을 알려 줍니다.

1. "할 일 앱을 만들고 싶어" → 질문에 하나씩 답하기(모르면 "추천대로") → 화면 미리보기 확인 → 승인
2. "1번 작업 해줘" → "다음 작업 해줘" 반복
3. "확인해줘" → "공개해도 돼?" → "배포해줘"
4. 다음 날 다시 열면: "어디까지 했지?"

**돈과 설정**
- 유료 서비스(카드 등록, 무료 한도 초과, 문자·AI처럼 쓴 만큼 내는 기능)가 필요하면 진행 전에 먼저 묻고 **무료 대안**과 **차선책**을 함께 보여 줍니다.
- DB·로그인·배포처 설정은 AI가 공식 CLI나 **화면 조작(computer use·브라우저 자동화)**으로 직접 합니다. 사용자는 로그인·결제·약관 동의만 하면 됩니다. 화면 조작이 없는 도구에서는 버튼 이름까지 적은 단계별 안내로 대신합니다.

`vibe-start`는 기획을 탄탄히 하려고 **한 번에 질문 하나씩**, 보기와 추천 답을 함께 묻습니다. AI가 대신 정한 것은 "가정"으로 따로 모아 승인 전에 보여 줍니다. 기획 품질 기준은 [`evals/planning-rubric.md`](evals/planning-rubric.md).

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
