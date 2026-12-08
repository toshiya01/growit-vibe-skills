"""agentskills.io 규칙 검사 + 분량 상한 + 참조 파일 링크. 실행: python3 tests/validate.py"""
import pathlib, re, sys
root = pathlib.Path(__file__).resolve().parent.parent / "skills"
errs, total, desc_total = [], 0, 0
version = (root.parent / "VERSION").read_text().strip()
dirs = sorted(p for p in root.iterdir() if p.is_dir())
names = {d.name for d in dirs}
for d in dirs:
    t = (d / "SKILL.md").read_text(encoding="utf-8")
    total += sum(len(f.read_bytes()) for f in d.rglob("*.md"))
    m = re.match(r"^---\n(.*?)\n---\n", t, re.S)
    if not m: errs.append(f"{d.name}: frontmatter 없음"); continue
    fm = dict(re.findall(r"^(\w[\w-]*):\s*(.*)$", m.group(1), re.M))
    if fm.get("name") != d.name: errs.append(f"{d.name}: name이 폴더명과 다름")
    if not re.fullmatch(r"[a-z0-9]+(-[a-z0-9]+)*", d.name) or len(d.name) > 64: errs.append(f"{d.name}: name 형식")
    desc = fm.get("description", "")
    desc_total += len(desc)
    if desc[:1] in "\"'" and desc[-1:] != desc[:1]: errs.append(f"{d.name}: description이 따옴표로 시작하면 YAML이 깨짐(따옴표로 끝나지 않음)")
    if not 0 < len(fm.get("description", "")) <= 1024: errs.append(f"{d.name}: description 길이")
    mv = re.search(r'^  version: "([^"]*)"$', m.group(1), re.M)
    if not mv or mv.group(1) != version: errs.append(f"{d.name}: metadata.version이 VERSION({version})과 다름")
    if len(t.splitlines()) > 150: errs.append(f"{d.name}: 150줄 초과")
    for link in re.findall(r"\]\(([^)#]+)\)", t):  # 상대 링크가 실제 파일인지
        if not link.startswith("http") and not (d / link).exists(): errs.append(f"{d.name}: 없는 파일 링크 {link}")
    for ref in re.findall(r"`(vibe-[a-z]+)`", t):  # 다른 스킬 이름이 실제로 있는지
        if ref not in names: errs.append(f"{d.name}: 없는 스킬 {ref}")
shared = {}  # 여러 스킬이 같은 이름의 참조 파일을 가지면 내용이 같아야 한다(설치 때 스킬끼리 파일을 공유할 수 없어 복사본을 둠)
for f in root.glob("*/references/*.md"): shared.setdefault(f.name, []).append(f)
for name, fs in shared.items():
    if len({f.read_bytes() for f in fs}) > 1: errs.append(f"references/{name}: 복사본 내용이 다름 ({', '.join(f.parent.parent.name for f in fs)})")
cl = root.parent / "CHANGELOG.md"  # 쉬운 말 변경 기록에 지금 버전이 있어야 업데이트 안내에 나온다
if not cl.exists() or f"## v{version} " not in cl.read_text(encoding="utf-8"): errs.append(f"CHANGELOG.md에 v{version} 항목 없음")
# 분량: AI가 매번 읽는 것만 엄격하게 본다(참고 파일은 필요할 때만 읽음)
if total > 56_000: errs.append(f"전체 {total}B > 56KB")  # 참고 파일 포함. 매번 읽히는 것은 아래 SKILL.md 상한이 막는다
for d in dirs:
    n = len((d / "SKILL.md").read_bytes())
    if n > 8_000: errs.append(f"{d.name}: SKILL.md {n}B > 8KB (불릴 때마다 통째로 읽힘 — 드물게 쓰는 절차는 references/로)")
if desc_total > 2_500: errs.append(f"스킬 설명 합계 {desc_total}자 > 2,500자 (도구의 스킬 목록 한도를 많이 차지함)")
print("\n".join(errs) or f"ok: v{version}, {len(dirs)}개, 전체 {total}B, 가장 큰 SKILL.md {max(len((d / 'SKILL.md').read_bytes()) for d in dirs)}B, 설명 합계 {desc_total}자")
sys.exit(1 if errs else 0)
