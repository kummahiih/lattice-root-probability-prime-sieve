#!/bin/sh
# Run from the repository root. Rebuild only in a fresh temporary directory.
set -eu
py=${PYTHON:-python3}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
sha256sum -c SHA256SUMS

# Keep the standalone abstract, citation keys and line links in sync
# with the files readers actually open.
"$py" -I -S -B - <<'PY'
import re
from pathlib import Path

draft = Path("revision/root-tower.tex").read_text(encoding="utf-8")
abstract = draft.split(r"\key{Abstract.}", 1)[1].split(r"\sub{", 1)[0].strip()
if abstract != Path("revision/abstract.txt").read_text(encoding="utf-8").strip():
    raise SystemExit("Draft and standalone abstracts differ")
keys = re.findall(r"\\bibitem\{([^}]+)\}", draft)
bib = Path("references.bib").read_text(encoding="utf-8")
if sorted(keys) != sorted(re.findall(r"^@\w+\{([^,]+),", bib, re.M)):
    raise SystemExit("Draft and BibTeX keys differ")
claims = Path("CLAIM_MAP.md").read_text(encoding="utf-8")
links = re.findall(r"\[`([\w.]+)`\]\((lean/[^)]+\.lean)#L(\d+)\)", claims)
aliases = Path("lean/LatticeFiltration/Claims.lean").read_text(encoding="utf-8")
names = re.findall(r"^theorem (sieve_\w+)", aliases, re.M)
if len(links) != 2 * len(names) or sorted(
        name for name, _, _ in links if name.startswith("sieve_")) != sorted(names):
    raise SystemExit("Expected one article link and one proof link per alias")
for name, path, number in links:
    line = Path(path).read_text(encoding="utf-8").splitlines()[int(number)-1]
    if not re.search(r"\b" + re.escape(name.split(".")[-1]) + r"\b", line):
        raise SystemExit(f"Stale claim link for {name} at {path} line {number}")
print(f"Verified the abstract, {len(keys)} bibliography keys and {len(links)} Lean links.")
PY

replay() {
    "$py" -I -S -B "$1" > "$work/replay.txt"
    diff -u "$2" "$work/replay.txt"
    printf '%s matched %s\n' "$1" "$2"
}
replay verify_root_tower.py expected-output.txt
replay verify_observables.py expected-observables.txt
replay verify_recovery.py expected-recovery.txt
"$py" -S -B -m doctest chapter.md

(
    cd lean
    lake build
    lake env leanchecker -v LatticeFiltration
    lake env lean Audit.lean > "$work/axioms.txt"
)
diff -u revision/axioms.txt "$work/axioms.txt"

cp revision/root-tower.tex "$work/"
(
    cd "$work"
    for pass in 1 2 3; do
        pdflatex -halt-on-error -interaction=nonstopmode root-tower.tex > "pass-$pass.txt" ||
            { tail -n 40 "pass-$pass.txt"; exit 1; }
    done
    if grep -E 'Warning:|Overfull|Underfull|Missing character' root-tower.log; then
        exit 1
    fi
)
cmp revision/root-tower.pdf "$work/root-tower.pdf"
printf '%s\n' 'All replays, the axiom audit and the rebuilt draft match.'
