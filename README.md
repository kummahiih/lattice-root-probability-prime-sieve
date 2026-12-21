# Canonical filtrations of dyadic sieve probability roots

[Paper draft](root-tower.pdf) · [LaTeX source](root-tower.tex) · [Worked chapter](chapter.md) · [Claim map](CLAIM_MAP.md) · [References](references.bib)

A difference of square roots of two arrival probabilities reads one
binary digit. Recording the changes in that digit at successively
halved graph sizes gives a lattice of integer signals. Which directions
enter its canonical filtration first?

## Start with the counter

The lowest three bits return from `111` to `000` both at 7 to 8 and
at 15 to 16. The drop is seven in both cases. The fourth bit separates
those events. One predecessor is prime, the other composite.

- **Page 2** explains how two walks give a bit and what the filtration measures.
- **Page 4** shows how averaging over a complete counter cycle tests membership in the lattice. The drop is a Mersenne number.
- **Page 7** proves the exact change in the final parity test when one more bit is read. An even split leaves the ratio unchanged. A five-to-one split takes it across the boundary in the second example.
- **Pages 10–11** explain why the critical coefficient is one sixth and construct both outcomes at equality.

The paper includes the definitions, proofs and finite enumeration.
The worked chapter uses only Python's standard library and the included
[verifier](verify_root_tower.py). The Lean project is independent of Python.

## Check the formal results

Use the version in [lean/lean-toolchain](lean/lean-toolchain).
The project uses the Lean standard library with no third-party packages.

```bash
cd lean
lake build
lake env leanchecker -v LatticeFiltration.Sieve.RootTower
lake env lean Audit.lean
```

[RootTower.lean](lean/LatticeFiltration/Sieve/RootTower.lean) contains
the proofs. [Audit.lean](lean/Audit.lean) prints the axioms of the 20 public
theorems. See the [claim map](CLAIM_MAP.md) for what each one proves.
The complete filtration and asymptotic arguments are written proofs.

## Reproduce the calculations

From the top level, using Python 3.10 or later, run

```bash
python -I -S -B verify_root_tower.py > /tmp/roots-replay.txt
diff -u expected-output.txt /tmp/roots-replay.txt
python -S -B -m doctest -v chapter.md
```

The [expected output](expected-output.txt) covers 8,190 binary increments,
1,113 points in the finite part of the window bound, 11 Gram matrices and
two comparisons across depths. The [replay manifest](certxiv.json) selects
the Lean project and Python verifier explicitly.

## Build the paper

Run `pdflatex -halt-on-error root-tower.tex` three times from this directory.
All figures and references are in the source. The separate BibTeX file
is provided for citation tools. The paper uses no shell escape or external data.
To check the distributed files run `sha256sum -c SHA256SUMS`.

This is a research draft. No journal verification tier or publication
status is claimed. The [license](LICENSE) accompanies the software.
