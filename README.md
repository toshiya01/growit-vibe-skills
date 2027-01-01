# Growit Vibe Skills

비개발자도 AI 코딩 도구로 **실제로 돌아가는 프로덕트**를 만들 수 있게 돕는 스킬 7개.
설치·가입·키 발급·GitHub 올리기처럼 **귀찮은 일은 AI가 브라우저를 직접 조작해 대신** 하고, 나는 로그인만 합니다.
Claude Code · Codex · Antigravity · Grok Build · Hermes에 같은 파일로 설치됩니다([Agent Skills 표준](https://agentskills.io)). 도구별로 실제 확인한 정도는 [evals/results.md](evals/results.md)에 적습니다(지금은 Codex에서 가장 많이 확인했고, 나머지는 확인 중입니다).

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
| 🤝 `vibe-setup` | 심부름 잘하는 비서 | 설치·가입·키 받기·GitHub 올리기를 브라우저로 대신 해요 (나는 로그인만) | "설치해줘", "가입해줘", "대신 해줘" |

### 사용 순서

```
① 기획        ② 만들기 (반복)          ③ 확인       ④ 안전 점검      ⑤ 공개
"만들고 싶어" → "다음 작업 해줘" ⟲  →  "다 됐어?" → "공개해도 돼?" → "배포해줘" → 🔗 링크
                                          │ ❌가 있으면 AI가 "바로 고칠까요?"
                                          └→ "네" → 고치고 자동으로 다시 확인
```

- 각 단계가 끝나면 AI가 **"다음: ○○라고 말하세요"** 를 알려 줘요.
- 멈췄다가 다시 할 땐 "어디까지 했지?", 망가지면 "되돌려줘".
- **돈이 드는 기능은 먼저 묻고** 무료 대안을 보여 줘요.
- 어느 단계에서든 막히면 **"대신 해줘"**. 귀찮은 일은 AI가 해요 ↓
- 기획 품질 기준: [`evals/planning-rubric.md`](evals/planning-rubric.md)

## 🤝 AI에게 맡기기

초보자가 막히는 곳은 코딩보다 **설치·가입·설정**입니다. 이런 일은 AI가 터미널과 **브라우저를 직접 조작해서** 합니다.

| 이렇게 말하면 | AI가 하는 일 | 내가 하는 일 |
|---|---|---|
| "Node 설치해줘" | 설치 확인 → 공식 설치 → 버전 확인 | 관리자 비밀번호 |
| "깃허브에 올려줘" | 저장소 만들기(기본 비공개) → 코드 올리기 → 주소 알려 주기 | GitHub 로그인 |
| "Supabase 가입하고 연결해줘" | 프로젝트·저장 공간 만들기 → 앱에 연결 → 기록 | 가입·로그인·인증 |
| "API 키 받아서 넣어줘" | 키 만들기 → `.env`에 바로 넣기 (채팅엔 안 보임) | 로그인 |
| "화면 눌러 봐줘" | 앱을 브라우저로 열어 직접 눌러 보고 캡처로 보여 주기 | 없음 |

- 사용자에게 넘기는 것은 **로그인·인증 코드·결제·약관 동의·관리자 비밀번호**뿐입니다.
- 유료 화면이 나오면 멈추고 묻습니다. 공개·배포·메일 보내기처럼 남에게 보이는 일도 누르기 전에 묻습니다.
- 브라우저 조작 도구(Claude in Chrome, computer use 등)가 없는 도구에서는 버튼 이름까지 적은 단계별 안내로 대신합니다.

## 설치

**가장 쉬운 방법 — AI에게 부탁하기.** Claude Code나 Codex를 열고 이렇게 말하세요.

> https://github.com/toshiya01/growit-vibe-skills 를 내 컴퓨터에 설치해줘. Git이나 Node가 없으면 그것도 설치해줘.

<details><summary>🤖 AI가 읽는 설치 순서</summary>

1. `git --version`으로 Git을 확인하고, 없으면 설치한다(macOS는 개발자 도구 설치 창 → 사용자가 [설치], Windows는 `winget install Git.Git`). Node.js는 앱 만들기에 필요하니 없으면 공식 LTS를 설치한다(관리자 비밀번호는 사용자).
2. `~/growit-vibe-skills`에 내려받는다. 이미 있으면 그 폴더에서 `./install.sh update`.
3. 지금 쓰는 도구 이름으로 `./install.sh <claude|codex|antigravity|grok|hermes>`를 실행한다. Windows는 `powershell -ExecutionPolicy Bypass -File install.ps1 <도구>`.
4. 설치된 `vibe-*` 폴더를 확인하고, "도구를 껐다 켜 주세요"라고 알린다.
5. 내려받기가 권한 문제로 실패하면 멈추고 사용자에게 알린다. 다른 경로에서 몰래 복사하지 않는다. 사용자 홈 폴더 밖에는 쓰지 않는다.
</details>

**직접 하기:**

```bash
git clone https://github.com/toshiya01/growit-vibe-skills.git
cd growit-vibe-skills
./install.sh claude        # 또는 codex / antigravity / grok / hermes / all
```

**Windows** (PowerShell을 열고):

```powershell
git clone https://github.com/toshiya01/growit-vibe-skills.git
cd growit-vibe-skills
powershell -ExecutionPolicy Bypass -File install.ps1 claude   # 또는 codex / antigravity / grok / hermes / all
```

프로젝트 하나에만 넣으려면 그 프로젝트 폴더에서 `경로/install.sh claude --project`(Windows는 `… install.ps1 claude -Project`).

**설치하면 AI 규칙 파일도 몇 줄 바뀝니다.** 전역 설치 때 Claude Code는 `~/.claude/CLAUDE.md`, Codex는 `~/.codex/AGENTS.md` 끝에 규칙 두 가지를 넣습니다: "새 앱은 질문부터"("질문 말고 바로 만들어줘"라고 해도 질문부터 하게 하려는 것)와 "기획이 있으면 스킬부터"("끝까지 다 해줘"라고 해도 저장·로그인 같은 (주의) 작업 앞에서 멈춰 묻게 하려는 것, 이 스킬로 만든 `PLAN.md`가 있는 프로젝트에서만). 원래 내용은 그대로 두고, 처음 고칠 때 `~/.growit-vibe-backup/`에 원본을 백업합니다. 넣고 싶지 않거나 빼려면 `./install.sh <도구> --no-rules`(Windows는 `-NoRules`), 다시 넣으려면 `--rules`. 프로젝트 설치와 Antigravity·Grok·Hermes는 규칙 파일을 건드리지 않습니다.

**git 설정도 한 줄 바뀝니다.** 전역 설치는 `git config --global init.templateDir`을 `~/.growit-vibe/git-template`으로 정해, 새로 만드는 저장소에 "저장 전 검사"(`.git/hooks/pre-commit`)가 들어가게 합니다. 이 검사는 `PLAN.md`가 있는 프로젝트에서만 동작하고, 이름·이메일이 비어 있거나 `.env`·비밀 열쇠가 저장 목록에 있으면 저장을 막고 AI가 할 일을 알려 줍니다(스킬 글만으로는 5번 중 2번만 지켜졌기 때문입니다). 이미 다른 `init.templateDir`을 쓰고 있으면 건드리지 않습니다. `--no-rules`(Windows는 `-NoRules`)는 이것도 같이 끄고, 이미 만든 프로젝트에서는 `.git/hooks/pre-commit`을 지우면 됩니다.

| 도구 | 전역 설치 위치 | 프로젝트 설치 위치 |
|---|---|---|
| Claude Code | `~/.claude/skills/` | `.claude/skills/` |
| Codex | `~/.agents/skills/` | `.agents/skills/` |
| Antigravity | `~/.gemini/config/skills/` | `.agents/skills/` |
| Grok Build | `~/.grok/skills/` | `.agents/skills/` |
| Hermes | `~/.hermes/skills/growit-vibe/` | — |

설치 후 도구를 다시 시작하세요. "할 일 앱을 만들고 싶어"처럼 말하면 `vibe-start`가 시작됩니다. `/vibe-build`처럼 이름으로 직접 부를 수도 있습니다(도구마다 다름).

> 다른 기획·브레인스토밍 스킬이 이미 설치돼 있으면 AI가 그쪽을 고를 수 있습니다. 이럴 땐 `/vibe-start`처럼 이름으로 직접 부르세요.
> **스킬이 너무 많으면(약 60개 이상) 말만으로는 잘 안 불립니다.** AI 도구는 스킬 목록에 쓰는 분량에 한도가 있어서(Claude Code는 문맥의 1%, Codex는 2% 또는 8,000자), 넘치면 스킬 **설명을 빼고 이름만** 보여 줍니다. 설치할 때 개수가 많으면 경고가 나옵니다.
> - 해결: `/vibe-start`처럼 **이름으로 부르기**(이름은 남아 있어서 됩니다), 또는 안 쓰는 스킬 정리.
> - 고급: Claude Code는 `skillListingBudgetFraction` 설정, Codex는 `~/.codex/config.toml`의 `skills.max_context_tokens`로 한도를 늘릴 수 있습니다.

## 업데이트

무엇이 바뀌었는지는 👉 [CHANGELOG.md](CHANGELOG.md) (쉬운 말 변경 기록)

**자동으로 알려 줍니다.** 기획·만들기·확인 스킬(`vibe-start`·`vibe-build`·`vibe-check`)이 시작될 때 새 버전이 있는지 확인하고(6시간에 한 번, 1초 이내), 있으면 "지금 업데이트 / 하루 뒤에 / 앞으로 자동으로" 중에 고르게 합니다. 인터넷이 안 되면 조용히 넘어갑니다.

바로 확인하려면 AI에게 **"새 버전 있어?"** 또는 **"업데이트해줘"** 라고 하세요. 직접 하려면:

```bash
cd growit-vibe-skills
./install.sh update          # 최신 버전 받기 + 설치된 모든 도구에 다시 설치
./install.sh --version       # 저장소 버전과 설치된 버전 비교
```

Windows는 `powershell -ExecutionPolicy Bypass -File install.ps1 update` / `… install.ps1 version`.

- 설치된 스킬 파일을 직접 고쳤다면, 덮어쓰기 전에 `~/.growit-vibe-backup/`에 자동 백업합니다.
- 다른 스킬에 합쳐진 예전 스킬(예: v0.1의 `vibe-plan`)은 자동으로 지워집니다.
- 프로젝트 설치는 그 프로젝트 폴더에서 `경로/install.sh update --project`.
- 업데이트 후 도구를 다시 시작하세요.
- 알림 설정: `~/.growit-vibe/update-check --auto`(앞으로 자동) · `--off`(알림 끄기) · `--on`(다시 켜기)

**스킬을 고치는 사람이라면**(맥·리눅스) `./install.sh claude --link`로 복사 대신 링크를 거세요. 저장소 파일을 고치거나 `git pull`만 하면 바로 반영됩니다. 링크 설치는 업데이트 알림이 자동으로 꺼집니다.

## 시험 (스킬을 고치는 사람용)

| 무엇 | 실행 | 언제 |
|---|---|---|
| 스킬 형식·분량 | `python3 tests/validate.py` | 올릴 때마다 자동 |
| 설치·업데이트 (맥·리눅스) | `tests/install-smoke.sh` | 올릴 때마다 자동 |
| 설치·업데이트 (Windows) | `powershell -ExecutionPolicy Bypass -File tests\install-smoke.ps1` | 올릴 때마다 자동 |
| 행동(여러 말투 × 여러 번) | `evals/suite.sh <결과 폴더>` | 스킬 문서를 고칠 때마다 손으로 (Codex 로그인 필요, `TOOL=claude`면 Claude Code로) |

행동 시험은 한 말투만 고치고 다른 말투가 깨지는 것을 잡으려는 것이라, 고친 사례만 돌리지 말고 **전부** 다시 돌립니다. 결과는 [evals/planning-rubric.md](evals/planning-rubric.md)에 적습니다.

## 버전 내는 법 (스킬을 고치는 사람용)

사용자에게 가는 것은 `main`뿐입니다. `main`의 `VERSION`이 올라가면 설치한 사람 모두에게 업데이트 알림이 갑니다.

- 고치는 일은 `dev` 브랜치에서 합니다. `dev`에 올리는 것은 사용자에게 가지 않습니다.
- 내보낼 때만 `dev`를 `main`에 합치고 `v0.8.0` 같은 태그를 붙입니다.
- **수업 기간에는 `main`에 올리지 않습니다.** 수업 중에 스킬 내용이 바뀌지 않게 하려는 것입니다. 급한 수정도 수업이 끝난 뒤에 냅니다.

## 라이선스
MIT
