"""agentskills.io 규칙 검사 + 분량 상한. 실행: python3 tests/validate.py"""
import pathlib, re, sys
root = pathlib.Path(__file__).resolve().parent.parent / "skills"
errs, total = [], 0
for d in sorted(p for p in root.iterdir() if p.is_dir()):
    t = (d / "SKILL.md").read_text(encoding="utf-8")
    total += len(t.encode())
    m = re.match(r"^---\n(.*?)\n---\n", t, re.S)
    if not m: errs.append(f"{d.name}: frontmatter 없음"); continue
    fm = dict(re.findall(r"^(\w[\w-]*):\s*(.*)$", m.group(1), re.M))
    if fm.get("name") != d.name: errs.append(f"{d.name}: name이 폴더명과 다름")
    if not re.fullmatch(r"[a-z0-9]+(-[a-z0-9]+)*", d.name) or len(d.name) > 64: errs.append(f"{d.name}: name 형식")
    if not 0 < len(fm.get("description", "")) <= 1024: errs.append(f"{d.name}: description 길이")
    if len(t.splitlines()) > 150: errs.append(f"{d.name}: 150줄 초과")
if total > 30_000: errs.append(f"전체 {total}B > 30KB")
print("\n".join(errs) or f"ok: {len(list(root.iterdir()))}개, {total}B")
sys.exit(1 if errs else 0)
