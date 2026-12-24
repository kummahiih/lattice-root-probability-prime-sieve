# Exact denominator recovery

[Draft PDF](root-tower.pdf#page=13) · [LaTeX](root-tower.tex) · [Abstract](abstract.txt) · [Claim map](../CLAIM_MAP.md#exact-populations-and-the-sieve-gap)

**Revision draft, 24 December 2026.** Section 4a complements
[published v2](https://certxiv.org/abs/certxiv:2612.00136v2) with
Proposition 5a on the unknown population. Section 1 already uses the
known degree sum. Its conclusions and the hypotheses of Proposition 5
are unchanged. The two pages fit between Sections 4 and 5 without
renumbering the original results.

The [22 December draft](https://github.com/kummahiih/lattice-root-probability-prime-sieve/pull/1)
gave the denominator classification, reciprocal rule and two witnesses
at arrival 5. This revision proves which cutoffs realize each example
and shows how a ticket measurement distinguishes the two graphs.
It also gives a cumulative determinant that passes both arithmetic
tests if mistaken for a quotient, yet returns the wrong population.

| Given | What is determined |
| --- | --- |
| Exact roots for disjoint labels in a uniform draw | The least population, all labelled counts and the unlabelled count up to a common positive integer multiple. The marked stages check order and ties. |
| A marked unit-offset ticket axis or its equal-length orthogonal block | For a positive count, the scale if the power and divisibility tests pass. A zero block requires unit squared length and leaves the scale free. |
| An exact unlabelled count | The scale when the primitive remainder is positive and the reading is a positive multiple. An exhaustive experiment requires zero. |
| Both roots at a live odd sieve arrival | A positive gap determines the degree sum and cutoff. A tie forces an even row. At arrival 3 the root 1/23 forces cutoff 12. At arrival 5 the root 1/46 gives exactly 12 and 20, distinguished by squared quotient covolumes 4 and 9. The root 1/44 gives no graph there. |
| Ordered quotient volumes of the dyadic jump lattice and the event total | Proposition 5 recovers the window class counts under Corollary 4. Its projected metric differs from the ticket metric. |

## Sources and checks

The [ticket construction](https://github.com/kummahiih/python-lattice-filtration-equations/blob/1d5c59f7a5b172d2d20927131c1d4a2652ac4830/doc/filtration-words.md)
and [denominator classification](https://github.com/kummahiih/python-lattice-filtration-equations/blob/1d5c59f7a5b172d2d20927131c1d4a2652ac4830/doc/population-counts.md)
come from chapters CC and CCI at [merge 1d5c59f](https://github.com/kummahiih/python-lattice-filtration-equations/pull/344).
The [Lean module](../lean/LatticeFiltration/PopulationCounts.lean) is a
byte-for-byte copy at that commit under the [same MIT license](../LICENSE).
[Recovery.lean](../lean/LatticeFiltration/Sieve/Recovery.lean) adds the
primitive divisor proof, exact power criterion and sieve deductions.
The [companion analysis](https://github.com/kummahiih/python-lattice-filtration-equations/blob/f8e3d88ad1a0936c6ad13cedfeb97bb6a7ee290e/paper/tied-roots/README.md#source-history-for-verification)
documents the general inverse and the earlier divisor bound. Here
the proofs start from the two report probabilities and use only
short divisor sums. The support and metric arguments are written in
the paper.

Run `sh verify_revision.sh` from the repository root with Lean 4.34.0,
Python 3.10 or later and pdfLaTeX. It verifies the [manifest](../SHA256SUMS),
compares the two draft abstracts, checks all 27 bibliography keys
and 96 Lean source links in the claim map, replays the three Python
scripts and 100 examples in the worked chapter, rebuilds and checks
the Lean modules, compares the [axiom report](axioms.txt) and rebuilds
the PDF in a temporary directory. Byte comparison uses the same TeX
distribution and fonts as the draft (pdfTeX 1.40.26, TeX Live 2025/dev,
Debian). See the [individual commands](../README.md#check-the-formal-results)
for other environments.

The [independent Python replay](../verify_recovery.py) uses integers and
fractions without importing the [companion implementation](https://github.com/kummahiih/python-lattice-filtration-equations/blob/1d5c59f7a5b172d2d20927131c1d4a2652ac4830/src/lattice_filtration_equations/population_counts.py).
Its [transcript](../expected-recovery.txt) records bounded checks, including
incompatible observations. The proofs at arrivals 3 and 5 cover every cutoff.

The [original files and verification record](https://github.com/kummahiih/lattice-root-probability-prime-sieve/tree/f7c2b34b0f4d262660b3bff9e44fd4c6b2c5253f)
belong to v2. The top-level manuscript, PDF and abstract retain their
original hashes. To review just the paper changes run
`diff -u root-tower.tex revision/root-tower.tex`.
