#!/bin/sh
# Run from the repository root. Rebuild only in a fresh temporary directory.
set -eu
py=${PYTHON:-python3}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
sha256sum -c SHA256SUMS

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
