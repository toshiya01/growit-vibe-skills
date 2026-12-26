# 자주 하는 일 — AI가 하는 순서

각 일은 **확인 → 하기 → 확인** 순서다. 이미 돼 있으면 하지 않고 "이미 있어요"라고 알린다. 🙋 표시는 사용자 차례.

## 터미널에서 부탁할 때
먼저 AI가 직접 실행해 본다(로그인 주소가 나오면 그 주소만 준다). AI가 할 수 없을 때만 아래처럼 부탁한다. 사용자 컴퓨터에 맞는 줄만 쓰고, 이미 아는 사람이면 1번은 뺀다.
> 1. 터미널을 열어 주세요. (Mac: ⌘+스페이스 → "터미널" 입력 → Enter / Windows: 시작 메뉴 → "PowerShell" 입력 → Enter)
> 2. 아래 한 줄을 복사해 붙여 넣고 Enter를 눌러 주세요: `npx vercel login`
> 3. 브라우저가 열리면 로그인하고, 끝나면 "했어요"라고 말해 주세요. 인증 코드나 비밀번호는 여기 채팅에 쓰지 마세요.

프로젝트 폴더에서 실행해야 하는 명령이면 2번 앞에 `cd "{폴더 전체 경로}"` 한 줄을 따로 넣는다.

## ① 프로그램 설치
- **확인**: `git --version`, `node -v`, `npm -v`. 이미 있으면 버전만 알린다.
- **Git**: macOS는 `git`을 실행하면 뜨는 "개발자 도구 설치" 창 → 🙋 [설치]. Windows는 `winget install Git.Git` → 🙋 관리자 확인. 끝나면 새 터미널에서 `git --version`.
- **Node.js**: 패키지 관리자가 있으면 그것으로(macOS `brew install node`, Windows `winget install OpenJS.NodeJS.LTS`). 없으면 브라우저로 nodejs.org의 LTS 설치 파일을 받아 열어 준다 → 🙋 관리자 비밀번호.
- **Git 이름·이메일**: `git config user.name`이 비어 있으면 커밋이 안 되거나, 컴퓨터 이름으로 지어낸 이름·이메일이 저장 기록에 남는다. 저장 기록에 남길 이름과 이메일을 🙋 한 번 묻고 설정한다(GitHub에 올릴 거면 GitHub 계정 이메일).
- **Growit 스킬 업데이트**("업데이트해줘", "새 버전 있어?"): `~/.growit-vibe/update-check --force`(Windows: `powershell -ExecutionPolicy Bypass -File ~/.growit-vibe/update-check.ps1 --force`)를 실행하고 출력 끝의 "[AI 안내]"대로 한다. `UP_TO_DATE`면 "이미 최신(v…)이에요"라고 알린다.
- **Growit 스킬**: 지금 쓰는 도구(Claude Code면 `claude`, Codex면 `codex` …)를 알아낸다. `~/growit-vibe-skills`에 내려받고(이미 있으면 `./install.sh update`) `./install.sh <도구>`(Windows는 `powershell -ExecutionPolicy Bypass -File install.ps1 <도구>`) 실행 → 설치된 `vibe-*` 폴더 확인 → "도구를 껐다 켜 주세요". 내려받기가 권한 문제로 실패하면 멈추고 알린다(다른 경로를 찾아 몰래 설치하지 않는다).

## ② GitHub에 올리기
- **확인**: `gh auth status`, `git remote -v`. 이미 연결된 저장소가 있으면 그대로 쓴다.
- **로그인**: `gh`가 있으면 `gh auth login --web` → 화면의 코드를 브라우저에 대신 입력 → 🙋 로그인·[Authorize]. `gh`가 없으면 브라우저로 github.com에 들어가 🙋 로그인(계정이 없으면 🙋 가입·이메일 인증).
- **저장소 만들기**: 이름은 프로젝트 폴더 이름. **기본은 비공개**로 만들고, 공개는 사용자가 원할 때만(먼저 묻기).
- **올리기**: `.gitignore`에 `.env`·`node_modules`가 있는지 확인 → 커밋 → `git push`. 올린 주소를 알려 준다.
- **막혔을 때 안내 예**: ① "github.com/new 를 열어 주세요" ② "Repository name 칸에 `our-bookshelf`를 넣어 주세요" ③ "Private을 고르고, README 추가는 체크하지 말고 [Create repository]를 눌러 주세요" — 한 번에 하나씩. 다 되면 연결과 올리기는 AI가 한다.

## ③ 서비스 가입·프로젝트 만들기
- **Vercel**(기본 배포처): `npx vercel login` → 열린 브라우저에서 🙋 로그인. 그다음 `vercel link`(프로젝트 만들기·연결), `vercel env add <이름>`(환경 변수), `vercel --prod`(배포).
- **Netlify**(돈을 버는 용도의 배포처): `npx netlify-cli login` → 열린 브라우저에서 🙋 로그인·[Authorize]. 그다음 `netlify sites:create`·`netlify link`(프로젝트), `netlify env:set <이름>`(환경 변수), `netlify deploy --build --prod`(배포). 무료는 배포 횟수에 한도가 있으니 고칠 것을 모아서 배포한다.
- **Cloudflare**: `npx wrangler login` → 열린 브라우저에서 🙋 로그인·[Allow]. 그다음 저장 공간(`wrangler d1 create <이름>`)·배포 프로젝트를 CLI로 만들고, 받은 ID를 설정 파일(`wrangler.toml`)에 넣는다.
- **Supabase**(기본 DB): MCP나 CLI가 있으면 그것으로, 없으면 대시보드에서 [New project]. 무료는 켜진 프로젝트 2개까지라 이미 2개면 🙋 묻는다(지우지 않는다): ① 안 쓰는 프로젝트를 잠시 멈추고 새로 만들기(추천, 어느 것이 안 쓰는 것인지는 사용자가 정함) ② 이미 쓰는 프로젝트에 넣기(SKILL.md "이미 쓰는 DB 보호"대로 만들 것과 키의 권한을 알린다). 테이블을 만들면 RLS를 켠다. 지역은 사용자와 가까운 곳(한국이면 Seoul). DB 비밀번호는 AI가 만들어 바로 `.env`에 넣고 채팅에 보이지 않는다.
- **그 밖의 서비스**: 공식 CLI → 공식 MCP → 대시보드 화면 조작 순서. 무료 플랜 확인은 SKILL.md의 "무료 확인"대로.

## ④ 키 받아 연결
- 대시보드의 키 화면에서 새 키를 만들고 이름은 앱 이름으로 붙인다.
- 값은 화면에서 읽어 바로 `.env`(로컬)나 배포처 환경 변수 칸에 쓴다. 채팅·로그·커밋에는 이름만 남긴다(`SOLAPI_API_KEY`처럼).
- 넣은 뒤 앱을 다시 켜서 연결되는지 본다.

## ⑤ 배포·주소
- 배포 자체는 `vibe-ship` 순서를 따른다. 여기서는 배포처 연결과 환경 변수 넣기만 한다.
- **내 도메인**: 사는 것은 유료라 먼저 묻는다(무료 대안: 기본 제공 주소). 이미 있으면 배포처의 도메인 화면에서 연결하고, DNS 화면에서 값을 넣는다 → 🙋 도메인 회사 로그인.

## ⑥ 화면 눌러 보기
- 앱을 실행하고 브라우저 조작 도구로 주소(`http://localhost:…`)를 연다.
- `SPEC.md` 확인 시나리오대로 직접 입력·클릭하고, 결과 화면을 캡처해 보여 준다. 휴대폰 크기(가로 390px)로도 한 번 본다.
- 화면 조작 도구가 없으면 사용자에게 열 주소와 누를 순서를 3줄로 알려 준다.
