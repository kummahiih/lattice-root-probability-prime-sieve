# Exact denominator recovery

[Draft PDF](root-tower.pdf#page=13) · [LaTeX](root-tower.tex) · [Abstract](abstract.txt) · [Claim map](../CLAIM_MAP.md#exact-populations-and-the-sieve-gap)

**Revision draft, 22 December 2026.** Section 4a adds Proposition 5a and
two worked sieve examples to [published v2](https://certxiv.org/abs/certxiv:2612.00136v2).
Section 1 already uses the known degree sum. Its conclusions and the
hypotheses of Proposition 5 are unchanged.

| Given | What is determined |
| --- | --- |
| Exact roots for disjoint labels in a uniform draw | The least population, all labelled counts and the unlabelled count up to a common positive integer multiple. The marked stages check order and ties. |
| A marked unit-offset ticket axis or its equal-length orthogonal block | For a positive count, the scale if the power and divisibility tests pass. A zero block requires unit squared length and leaves the scale free. |
| An exact unlabelled count | The scale when the primitive remainder is positive and the reading is a positive multiple. An exhaustive experiment requires zero. |
| Both roots at a live odd sieve arrival | A positive gap determines the degree sum. A tie fixes an even row length up to scale. Full graph equations force cutoff 12 for arrival 3 with roots 1/23, but allow cutoffs 12 and 20 for arrival 5 with roots 1/46. |
| Ordered quotient volumes of the dyadic jump lattice and the event total | Proposition 5 recovers the window class counts under Corollary 4. Its projected metric differs from the ticket metric. |

## Sources and checks

The [ticket construction](https://github.com/kummahiih/python-lattice-filtration-equations/blob/1d5c59f7a5b172d2d20927131c1d4a2652ac4830/doc/filtration-words.md)
and [denominator classification](https://github.com/kummahiih/python-lattice-filtration-equations/blob/1d5c59f7a5b172d2d20927131c1d4a2652ac4830/doc/population-counts.md)
come from chapters CC and CCI at [merge 1d5c59f](https://github.com/kummahiih/python-lattice-filtration-equations/pull/344).
The [Lean module](../lean/LatticeFiltration/PopulationCounts.lean) is a
byte-for-byte copy at that commit under the [same MIT license](../LICENSE).
[Recovery.lean](../lean/LatticeFiltration/Sieve/Recovery.lean) adds the
primitive divisor proof, exact power criterion and sieve deductions.
The support and metric arguments are written in the paper.

Run `sh verify_revision.sh` from the repository root with Lean 4.34.0,
Python 3.10 or later and pdfLaTeX. It verifies the [manifest](../SHA256SUMS),
replays the three Python scripts and worked chapter, rebuilds and checks
the Lean modules, compares the [axiom report](axioms.txt) and rebuilds
the PDF in a temporary directory. Byte comparison uses the same TeX
distribution and fonts as the draft (pdfTeX 1.40.26, TeX Live 2025/dev,
Debian). See the [individual commands](../README.md#check-the-formal-results)
for other environments.

The [independent Python replay](../verify_recovery.py) uses integers and
fractions without importing the [companion implementation](https://github.com/kummahiih/python-lattice-filtration-equations/blob/1d5c59f7a5b172d2d20927131c1d4a2652ac4830/src/lattice_filtration_equations/population_counts.py).
Its [transcript](../expected-recovery.txt) records bounded checks, including
incompatible observations. The arrival 3 proof covers every cutoff.

The [original files and verification record](https://github.com/kummahiih/lattice-root-probability-prime-sieve/tree/f7c2b34b0f4d262660b3bff9e44fd4c6b2c5253f)
belong to v2. The top-level manuscript, PDF and abstract retain their
original hashes. To review just the paper changes run
`diff -u root-tower.tex revision/root-tower.tex`.
