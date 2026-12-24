# Canonical filtrations of dyadic sieve probability roots

**Published v2** · [certXiv:2612.00136v2](https://certxiv.org/abs/certxiv:2612.00136v2) · [Zenodo v2](https://doi.org/10.5281/zenodo.25516844) · [Published PDF](root-tower.pdf)

[Revision draft](revision/root-tower.pdf) · [LaTeX source](revision/root-tower.tex) · [Revision summary](revision/README.md) · [Worked chapter](chapter.md) · [Claim map](CLAIM_MAP.md) · [Literature study](literature.md) · [BibTeX](references.bib)

In edge units the difference of two probability roots reads one
binary digit. Recording the changes in that digit at successively
halved graph sizes gives a lattice of integer signals. Which directions
enter its canonical filtration first?

## Which counts survive without the degree sum?

[Section 4a](revision/root-tower.pdf#page=13) asks what can be recovered
from the roots alone. A uniform experiment with disjoint labels admits
every positive multiple of its primitive population. A marked ticket
length for a positive count or a known positive unlabelled count can
fix the scale. In a sieve, a positive difference of roots already gives
the reciprocal of the degree sum.

A positive gap also identifies the cutoff because each new vertex
adds at least the edge from 1. A tie leaves the scale free under
the excess test alone. Requiring a genuine divisibility graph gives
the following complete lists.

| Odd arrival | Common root | Possible cutoffs | Degree sums | Squared ticket quotient covolumes |
| ---: | ---: | --- | --- | --- |
| 3 | 1/23 | 12 | 46 | 9 |
| 5 | 1/46 | 12, 20 | 46, 92 | 4, 9 |
| 5 | 1/44 | None | None | None |

Try the [worked example](chapter.md#what-if-the-degree-sum-was-lost)
or inspect the [proofs](CLAIM_MAP.md#exact-populations-and-the-sieve-gap).
Proposition 5 continues to recover jump-class counts from the ordered
quotient volumes and the event total under Corollary 4.

## How the walkers find a Mersenne length

Follow arrival 5 as the graph shrinks from 35 to 17 to 8 to 4.
The row has seven origins, then three, then one, then none.
At each live step the two probability roots reveal one more retained
origin than deleted origin. To reverse a step, double the count and
add this extra origin. Starting from the empty row gives 0, 1, 3, 7.

The [walker proof](lean/LatticeFiltration/Sieve/Walker.lean) shows that
the rule works in both directions. After d readings of one, the row must
disappear immediately for its initial length to equal two to the power d
minus one. A row of length 23 also begins with three ones, but still has
two origins at the next step. The rule detects both 7 and 15, so it
characterizes Mersenne numbers without testing primality.

- **Pages 2–3** explain how two walks give a bit and what the filtration measures.
- **Page 4** derives the Mersenne length from the walks, including the stopping rule.
- **Page 5** shows how averaging over a complete counter cycle tests membership in the lattice.
- **Pages 6–8** derive the polynomial examples and prove the five solutions of the classical equation.
- **Page 11** proves the exact change in the final parity test when one more bit is read. An even split leaves the ratio unchanged. A five-to-one split takes it across the boundary in the second example.
- **Pages 12–14** distinguish two inverse problems, one for jump classes and one for the original experiment.
- **Pages 16–17** explain why the critical coefficient is one sixth and construct both outcomes at equality.
- **Pages 18–19** compare the probability-root derivation with Ramanujan sums and identify the role of Pearson divergence.
- **Pages 20–23** derive the flag and deterministic preparations, follow seven labels gate by gate and explain how a second Hadamard measurement reveals coherence.
- **Pages 24–25** separate formal and written arguments and give the references.

The paper includes the definitions, proofs and finite enumeration.
The worked chapter uses only Python's standard library and the included
[verifier](verify_root_tower.py). The Lean project is independent of Python.

## How the square and cube enter

A first reading of one requires an odd length. Every positive power of
an integer has the same parity as the integer. In the family with a
power term, a linear term and an odd constant, the two coefficients
must therefore sum to an even number. This is the depth-one lattice
condition. Taking both coefficients equal to one gives the following
examples. The degree is a choice.

| Length | Inputs giving a complete run | Prime lengths among them |
| --- | --- | --- |
| $t^2+t+1$ | 0, 1, 2, 5, 90 | 3, 7, 31, 8191 |
| $t^2+t+41$ | None | None |
| $t^3+t+1$ | 0, 1, 3 | 3, 31 |

For a complete run of depth $d$, adding one to the length has to give
the first positive point on the last lattice axis, at $2^d$.
Euler’s quadratic can produce as many initial ones as we ask for by
changing the input. It never reaches that first point. Sections 1b–1c
give the proofs for all nonnegative inputs. The [Lean statements](lean/LatticeFiltration/Claims.lean)
include the full Ramanujan–Nagell theorem used for the first row.

## From the gates to the sieve

[Shukla and Vedula](https://doi.org/10.1007/s11128-024-04258-4)
prepare a uniform interval. The [Lean proof](lean/LatticeFiltration/Sieve/ShuklaVedula.lean)
starts with the all-zero register and applies their gates. For seven
labels the interval omits 111. Flipping all three bits moves the
omission to 000, leaving precisely the origins of the walker row.
This works for any Mersenne length, including composite lengths.

- `prepare_uniform` proves the interval result for an increasing list of set bits. `arbitrary_length` covers every positive size.
- `from_gates` verifies the signed amplitudes after the final flips. `gate_density` and `gate_origins` check coherence and the correspondence with the graph.
- [Complement.lean](lean/LatticeFiltration/Sieve/Complement.lean) proves the converse for a full complement at fixed width.
- [Preparation.lean](lean/LatticeFiltration/Sieve/Preparation.lean) checks the alternative flag circuit and its readout. The zero-mask probability is 7/8 in the example, compared with 1/8 for an incoherent mixture.

## Check the formal results

For a single local check, run `sh verify_revision.sh` from the top level.
It also runs the arithmetic replays and compares a fresh PDF with the draft.
See the [build environment](revision/README.md#sources-and-checks) for byte reproduction.

Use the version in [lean/lean-toolchain](lean/lean-toolchain).
The project uses the Lean standard library with no third-party packages.

```bash
cd lean
lake build
lake env leanchecker -v LatticeFiltration
lake env lean Audit.lean
```

[RootTower.lean](lean/LatticeFiltration/Sieve/RootTower.lean) contains
the lattice results. [Audit.lean](lean/Audit.lean) reports the axioms for 171 public
theorems and 48 named restatements for the article. See the [claim map](CLAIM_MAP.md) for what each one proves.
The complete filtration and asymptotic arguments are written proofs.

## Reproduce the calculations

From the top level, using Python 3.10 or later, run

```bash
python -I -S -B verify_root_tower.py > /tmp/roots-replay.txt
diff -u expected-output.txt /tmp/roots-replay.txt
python -I -S -B verify_observables.py > /tmp/observables.txt
diff -u expected-observables.txt /tmp/observables.txt
python -I -S -B verify_recovery.py > /tmp/recovery.txt
diff -u expected-recovery.txt /tmp/recovery.txt
python -S -B -m doctest -v chapter.md
```

The [expected output](expected-output.txt) covers 8,190 binary increments,
1,113 points in the finite part of the window bound, 11 Gram matrices and
two comparisons across depths. The [second replay](verify_observables.py)
checks 13 Pearson examples, interval preparations for lengths 1 through
255, all 502 length and width pairs through eight bits, and both routes
through eleven bits. It also checks the polynomial examples through depth
256 and tests the lifting identities. Compare the [recorded output](expected-observables.txt).
The [third replay](verify_recovery.py) enumerates 1,819 possible
experiments on three labels and checks all 2,450 live odd arrivals
from 3 through cutoff 100. It tests the graph equations on 2,226
arrival and root pairs and reproduces the divisor bounds for the
three ties above. Compare the [recovery output](expected-recovery.txt).
The [replay manifest](certxiv.json) selects the Lean project and all
three Python scripts.

## Build the paper

Build the draft in its own directory to keep the published files intact.

```bash
cd revision
pdflatex -halt-on-error root-tower.tex
pdflatex -halt-on-error root-tower.tex
pdflatex -halt-on-error root-tower.tex
cd ..
```

All figures and references are in the source. The separate BibTeX file
is provided for citation tools. The paper uses no shell escape or external data.
To check the distributed files run `sha256sum -c SHA256SUMS`.

[Published version 2](https://certxiv.org/abs/certxiv:2612.00136v2)
corresponds to [commit f7c2b34](https://github.com/kummahiih/lattice-root-probability-prime-sieve/tree/f7c2b34b0f4d262660b3bff9e44fd4c6b2c5253f).
Its [PDF](root-tower.pdf), [source](root-tower.tex) and [abstract](abstract.txt)
remain at the top level. The [draft](revision/) has separate files.
[Version 1 on certXiv](https://certxiv.org/abs/certxiv:2612.00136v1)
precedes the polynomial sections. Each version has its own verification
record. The [license](LICENSE) accompanies the software.
