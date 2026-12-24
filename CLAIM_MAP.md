# What has been checked?

[Manuscript](revision/root-tower.pdf) · [Formal source](lean/LatticeFiltration/Sieve/RootTower.lean) · [Axiom audit](lean/Audit.lean) · [Finite replay](verify_root_tower.py)

The default build includes **171 primary public theorems** across 17
proof modules. The original 142 cover the lattice, walkers, gates and
polynomial rows. Fourteen come from Chapter CCI and fifteen from the
[recovery proofs](#exact-populations-and-the-sieve-gap). The
[article interface](lean/LatticeFiltration/Claims.lean) gives 48 results
stable names. The [key table](#article-keys-and-proofs) links each
statement to its proof. Including these aliases, the axiom audit covers
**219 declarations**. An alias introduces no new mathematical result.

To reproduce the audit with the pinned Lean toolchain, run these commands
from the directory containing this file.

```bash
cd lean
lake build
lake env leanchecker -v LatticeFiltration
lake env lean Audit.lean
```

The audit reports the axioms used by each declaration. The only ones
reported are `propext`, `Classical.choice` and `Quot.sound`. The hypotheses
on the input data are part of the statements and should be read alongside
that report.

## The jump lattice

The declarations in this table belong to `Sieve.RootTower`.

| Claim in the paper | Lean declarations | Scope |
| --- | --- | --- |
| §1a, equation (2) | `weightedJump_mod`, `mersenne_before_reset`, `weightedJump_reset` | Differences of actual floor bits at successive integers, at every depth. The integer argument is the predecessor of the cofactor. |
| §1, Proposition 1 | `compress_iff`, `dyadic_compress`, `JumpSpan.congruence`, `jump_span_iff` | Equivalence of the recursively generated integral span and a single divisibility condition. The identification with measured columns is proved in the paper. |
| §1a, Corollary 1a | `period_sum`, `integral_period_mean_iff`, `final_indicator_iff` | Sum over a complete cycle, membership via integral mean, and exactly which multiples of the last indicator belong. The quotient group interpretation follows in the text. |
| §§2–3, Theorem 3 and Corollary 4 | `pair_lower_bound`, `pair_witnesses`, `pair_test_iff`, `parity_test_iff` | Two-dimensional minimum and determinant comparison, including the final bound of four. The local model uses positive, ordered integer weights after common scaling. |
| §3, compression | `diagonal_lift`, `contrast_kernel`, `schur_identity`, `compression_equal_iff` | Lift, kernel, completion of the square and the equal-split identity. Orthogonal projection over the reals is justified in the paper. |
| §3a, Proposition 4a | `refinement_difference`, `refinement_order` | Exact change, monotonicity and equality criterion for the rational reciprocal recursion. The list stores all intervening weights, excluding the initial and final weights. The consequence for survival uses Corollary 4. |

## How two walkers identify a Mersenne length

[MeanSquare.lean](lean/LatticeFiltration/Sieve/MeanSquare.lean) gives
the counting argument in `Sieve.MeanSquare`. [Walker.lean](lean/LatticeFiltration/Sieve/Walker.lean)
uses it in `Sieve.Walker`. The arrival is fixed and odd, at least three.
Each walker independently picks a uniform directed edge, so both walkers
may pick the same one. The total number of directed edges can change
with the graph size. Lean takes it as a positive parameter on each live
graph. The probability model assumes these uniform independent choices.

| Claim on pages 3–4 | Lean declarations | Scope |
| --- | --- | --- |
| Eligible origins | `mem_origins`, `origins_nodup`, `retained_iff`, `report_counts` | The hub and the larger multiples each occur once. The reports split them by cofactor parity. |
| Two walkers | `pairs_length`, `report_root`, `row_excess`, `bit_eq`, `pair_excess` | Counts of ordered pairs, integer square roots and the parity of the row length. |
| Probability roots | `stationary_edge`, `probability_root`, `recover_excess`, `root_one_iff` | Cancellation of the degree, unique nonnegative rational roots and their difference in edge units. |
| Repeated observations | `half_row`, `unpack_eq`, `readBits_eq`, `walker_reconstruction` | Halving the graph halves the row with rounding down. Enough readings reconstruct the initial count. |
| Prefix and stopping rule | `all_ones_iff`, `row_gone_iff`, `walker_iff_mersenne`, `probability_run_iff` | A prefix of d ones says that two to the power d divides the length plus one. Immediate disappearance gives equality. The last theorem starts with the two exact probabilities at every live scale. |
| Reversing the observations | `reverse_step`, `rebuild_eq`, `reconstruct` | Start at zero, double and add one at each reverse step. The result agrees with the reconstructed row. |
| Links to §§1a and 10b | `next_reset`, `observed_gate_origins` | A prefix determines the next weighted drop. A complete run of positive length supplies the size hypothesis for the gate proof and identifies each origin uniquely. |

## Exact populations and the sieve gap

[Section 4a](revision/root-tower.pdf#page=13) starts with exact rational
roots of disjoint labels on one uniform draw. [PopulationCounts.lean](lean/LatticeFiltration/PopulationCounts.lean)
is the unchanged [Chapter CCI source](https://github.com/kummahiih/python-lattice-filtration-equations/blob/1d5c59f7a5b172d2d20927131c1d4a2652ac4830/lean/LatticeFiltration/PopulationCounts.lean).
Its namespace is `LatticeFiltration.PopulationCounts`. [Recovery.lean](lean/LatticeFiltration/Sieve/Recovery.lean)
uses it and the existing walker proofs in the namespace `Sieve.Recovery`.

| Passage | Primary declarations | What Lean checks |
| --- | --- | --- |
| Proposition 5a, integrality | `base_pos`, `one_iff`, `fits_iff`, `count_iff`, `total_scale` | Reduced fractions force a common denominator and scale each count and the total. |
| Proposition 5a, capacity | `population_iff`, `exhaustive_iff`, `unlabelled_iff` | Positive population and capacity at the base, exhaustive labels and the joint classification of population and unlabelled count. |
| Primitive normalization | `Recovery.primitive` | A common divisor of the denominator and every base count is one. The scaled gcd follows in the text. |
| Marked stages and readings | `order_iff`, `reading_iff`, `length_iff` | Scaling preserves comparisons. Exact division and the zero case for counts and squared lengths. |
| Squared quotient covolume | `block_iff`, `Recovery.quotient_iff` | Collision of two powers and the full exact-root and divisibility test for positive width, assuming the ticket formula. |
| Four marks at cutoff 12 | `sieve_iff`, `sieve_counts`, `Recovery.cutoff_twelve` | Given roots imply the family. Separately, the degree sum and actual report pairs give the stated roots. |
| [Positive or zero gap](revision/root-tower.pdf#page=14) | `Recovery.pair_scale_iff`, `Recovery.row_recovery`, `Recovery.equal_pair_iff` | The excess restriction at any positive scale, parity and reciprocal from exact rational roots, and the equal-count row test. Uses `report_counts`, `pairs_length`, `row_excess` and `recover_excess`. |
| Positive gap and cutoff | `Recovery.degreeSum_strict`, `Recovery.gap_unique` | The divisor sum increases strictly from cutoff 1. Two live graphs with the same positive-gap root pair at the same odd arrival have the same cutoff. |
| Positive tie at a known odd arrival | `Recovery.tied_iff` | Starting from `observed` for two actual report pairs, a reduced root $a/b$ occurs exactly when $L_N=bk$ and $\lfloor N/n\rfloor=2ak$ for some positive integer $k$. Uses `probability_root`, `one_iff` and `equal_pair_iff`. |
| Distinguishing graphs by the ticket metric | `Recovery.tied_metric_unique` | Given a common positive tie, equality of the two squared ticket expressions forces equal cutoffs by `block_iff` and strict growth. |
| Arrival 3 | `Recovery.arrival_three`, `Recovery.arrival_three_unique`, `Recovery.cutoff_twelve` | The power nine selects scale two. The first six summands and the witness force cutoff 12 for root 1/23. |
| Arrival 5 | `Recovery.ambiguous_five`, `Recovery.arrival_five_iff`, `Recovery.impossible_five` | The first ten summands bound the scale. Exactly 12 and 20 realize 1/46. No cutoff realizes 1/44. Both rows use the private lemma `prefix_bound`. |

**Written proofs.** The text constructs disjoint supports, identifies the
unit-offset Gram matrix and proves semistability of the tied orthogonal
quotients. This supplies the geometric hypotheses for the arithmetic
reading tests. The row theorem takes any positive mass. The graph
theorems use the divisor sum as the definition of `degreeSum`.
Counting graph edges to identify that sum with the stationary mass is a
written argument. Proposition 5 still uses the total event count and
the ordered quotient volumes of the dyadic jump lattice.

**Independent execution.** [The replay](verify_recovery.py) groups 1,819
count triples at sizes 1–12 by their 1,537 distinct root triples. It
also enumerates oriented edges at cutoffs 3–100, checking 1,718 positive
and 732 zero gaps, and rejects inconsistent stages, powers and scales.
It compares the graph criterion with the edge lists for 2,226 pairs
of an arrival and a candidate tie, including 1,528 without a match
in range. It also reproduces the three short divisor bounds and the
perfect-square cumulative determinant example. The [recorded output](expected-recovery.txt)
gives finite checks. The Lean and written classifications of the three
ties have no assumed ceiling on the cutoff.

## Polynomial rows and the stopping rule

Pages 6–8 use nonnegative integer inputs. Write $m$ for the initial row
length. A prefix of $d$ ones puts $m+1$ on the final axis of the
full-period jump lattice. A complete run puts it at the **first positive
point** there. For example, 7 and 47 both give three ones. Only the row
of length 7 disappears immediately afterwards.

| Passage | Lean source and declarations | Scope |
| --- | --- | --- |
| §1b, Proposition 1b | [Lines](lean/LatticeFiltration/Sieve/Lines.lean) · `axis_iff`, `first_iff`, `prefix_axis`, `complete_axis` | Axis membership is divisibility by $2^d$. The first positive coordinate is $2^d$. The last equivalence starts from the actual rational root readings. |
| §1b, coefficient test | [Lines](lean/LatticeFiltration/Sieve/Lines.lean) · `parity_lattice` | For $r$ positive, $at^r+bt+c$ is always odd exactly when $c$ is odd and the coefficient pair belongs to the depth-one lattice. The family of polynomials is a choice. |
| §1b, quadratic prefixes | [Polynomial](lean/LatticeFiltration/Sieve/Polynomial.lean) · `walker_prefix_iff`, `probability_iff`, `probability_prefix_iff`, `prefix_period` | For $N=n(t^2+t+c)$, divisibility gives the prefix and equality gives termination. The probability interpretation of the prefix applies at every live scale. |
| §1b, lifting | [Polynomial](lean/LatticeFiltration/Sieve/Polynomial.lean) · `prefix_lift`, `prefix_exists`, `prefix_unique` and [Lines](lean/LatticeFiltration/Sieve/Lines.lean) · `two_residues` | For odd $c$ and positive depth, exactly one input residue of each parity gives the requested prefix. Each solution has a unique lift at the next depth. |
| §1c, Euler's quadratic | [Polynomial](lean/LatticeFiltration/Sieve/Polynomial.lean) · `euler_not_power`, `euler_never_complete`, `euler_live_prefix` | The 63 input residues of $t^2+t+42$ miss the six powers of two modulo 63. At each positive depth either parity has a witness with a live row after the prefix. The witness may change with depth. |
| §1c, three-term sum | [Repunit](lean/LatticeFiltration/Sieve/Repunit.lean) · `square_iff`, `listed_value`, `run_iff`, `listed_run`, `all_runs` | Completing the square gives the classical equation. The five pairs $(t,d)$ are $(0,1)$, $(1,2)$, $(2,3)$, $(5,5)$ and $(90,13)$. The proof covers $N=n(t^2+t+1)+s$ for every $0\le s\lt n$. |
| §1c, prime lengths | [Repunit](lean/LatticeFiltration/Sieve/Repunit.lean) · `prime_values`, `all_primes` | Trial division and a bound on the smaller factor certify the four prime lengths 3, 7, 31 and 8191. Length 1 is excluded. |
| §1c, cubic | [Cubic](lean/LatticeFiltration/Sieve/Cubic.lean) · `row_iff`, `probability_iff` and [Lines](lean/LatticeFiltration/Sieve/Lines.lean) · `four_terms` | For $t^3+t+1$ the only pairs are $(0,1)$, $(1,2)$ and $(3,5)$. The separate four-term sum $t^3+t^2+t+1$ factors as $(t+1)(t^2+1)$. |
| Page 8, integer pairs | [Seven](lean/LatticeFiltration/Sieve/Seven.lean) · `P_succ`, `pair_add`, `pair_lift`, `classify` | Multiplication in the basis $1,\theta$ and lifting modulo powers of seven restrict the odd indices at least three with second coefficient $-1$ to 3, 5 and 13. |
| Page 8, descent and conclusion | [Descent](lean/LatticeFiltration/Sieve/Descent.lean) · `pair_descent` and [Nagell](lean/LatticeFiltration/Sieve/Nagell.lean) · `pair_sign`, `ramanujan_nagell` | Norm descent forces the second coefficient to be a unit. Its sign at odd indices at least three is negative. The proof includes the even exponents and the small cases and covers every natural solution of $x^2+7=2^k$. |

The two intermediate results `classification` and `prime_classification`
take an explicit Ramanujan–Nagell premise. The final results `all_runs`
and `all_primes` discharge it with `Sieve.Nagell.ramanujan_nagell`.
The separate kernel calculation `classification_256` checks all depths
through 256 without bounding $t$. The unrestricted proofs do not use
that calculation.

For Euler's quadratic and the cubic, the probability statements use
$N=nF(t)$. The extension to the rest of the same plateau follows in the
paper from the unchanged integer quotient and `probability_run_iff`.

## From single gates to a walker row

In [ShuklaVedula.lean](lean/LatticeFiltration/Sieve/ShuklaVedula.lean)
the names belong to `Sieve.Circuit`. The proof follows
[Algorithm 1 of Shukla and Vedula](https://arxiv.org/pdf/2306.11747v2#page=4).
A list represents a sum of signed square roots of rational numbers.
All amplitudes have a common scale of one over the square root of the
target size. The input is a single occupied label zero. Controlled
gates operate on pairs of amplitudes, including their minus signs.
The proof derives the empty input partners at each active gate.

| Claim | Lean declarations | Scope |
| --- | --- | --- |
| §10a, labeling | `bitLow`, `bitHigh`, `bitEnough`, `bitMinus`, `bitPlus`, `bitIndependent` | The two labels of a gate pair and the unchanged control bit. |
| §10a, input | `weight_cons`, `weight_dvd`, `binary_expansion`, `xs_initial` | Increasing bit positions for every positive length and the initial sequence of X gates. |
| §10a, induction | `spread_block`, `spread_full`, `pos_self`, `rotation_blocks`, `layer_step`, `finish` | Hadamard spreading, rotation coefficients and the invariant for the remaining labels. |
| §10a, conclusion | `prepare_uniform`, `arbitrary_length` | Equal positive terms inside the interval and no terms outside. Includes the power-of-two and singleton cases. |
| §10b, composition | `range_weight`, `mersenne_uniform`, `from_gates`, `gate_density`, `gate_origins` | Full path from the initial register through the deterministic circuit and complement to the accepted state and its origins. |

[Complement.lean](lean/LatticeFiltration/Sieve/Complement.lean)
isolates the permutation in `Sieve.Complement`. The statements
`flip_length`, `flip_twice`, `flip_value` and `allX_twice` give its
action and inverse. `exact_length_iff` proves the converse for a full
complement at fixed width. `flipped_amplitude`, `flipped_mass`,
`same_state` and `flipped_origins` apply to a uniform interval input.
The preceding gate proof supplies that input.

## Flag measurement and interference

[Walsh.lean](lean/LatticeFiltration/Sieve/Walsh.lean) and
[Origins.lean](lean/LatticeFiltration/Sieve/Origins.lean) use `Sieve.Walsh`.
[Preparation.lean](lean/LatticeFiltration/Sieve/Preparation.lean) uses
`Sieve.Preparation`.

| Claim | Lean declarations | Scope |
| --- | --- | --- |
| §§10–11, words | `mem_labels`, `labels_nodup`, `labels_length`, `sign_zero`, `complete_sum`, `punctured_sum` | All binary words once, then the character sums before and after removing zero. |
| §10, indexing | `value_lt`, `value_zero`, `value_injective`, `value_surjective`, `mem_punctured`, `value_bijection` | Labels with positive value correspond exactly to the required interval. |
| §§10–11, graph | `origin_parity`, `units_sign`, `origin_injective`, `origin_bijection` | Hub and larger multiples. Parity agreement assumes an odd row. |
| §10, preparation | `flag_involutive`, `had_vacuum`, `projected`, `masses`, `success`, `conditional_state` | Reversible flag, Hadamard output, accepted branch, probability and all density entries at positive depth. |
| §10, support | `supported_iff`, `prepared_origins` | Each eligible origin occurs once. |
| §11, readout | `readout`, `nonzero_readout`, `conditional_readout`, `parity_readout` | Signed numerator, nonzero joint probability, conditional probabilities for all masks and deleted minus retained count on the actual origins. |

The gate model is symbolic. Interpretation of its operations over the
real numbers, the measurement postulate, the comparison with a classical
mixture and resource counts are written arguments. Numerical gate
synthesis, hardware accuracy and any prime-specific speedup are outside
the claims.

## Other evidence

- Lemma 2, the global ordering and the passage to the canonical filtration in Theorem 3, the survival criterion for the entire flag and Proposition 5 have written proofs.
- Theorem 6 combines a written argument with a finite calculation. Page 24 includes executable code for all 1,113 mesh points. The verifier also checks the large-window margins and the rational recursion bounds.
- Theorem 7 and Proposition 8 have written proofs. Neither uses the mesh calculation. The limits concern varying windows and depths, while Proposition 4a fixes the window.
- Section 8 compares the derivations. Proposition 9 is a written identification of the ratio with a scaled Pearson divergence. The [observable replay](verify_observables.py) checks examples, both gate schedules, the complement test and the coherence comparison independently.
- The Python replay checks one cycle at each depth from 1 through 12, 11 finite examples by direct bit differences and Gram projection, and two gains under refinement. The finite examples do not prove universal statements.
- The observable replay also checks 12,000 coefficient and input combinations, both parities at depths 1 through 12 for each quadratic, the exclusion modulo 63, all three polynomial families through depth 256 by integer bracketing, trial division for four prime values and five levels of the recurrence modulo powers of seven.

The formal statements concern the specified arithmetic models. The
kernel does not certify the Python implementation, the interpretation of
the stochastic model, priority, or every manuscript claim.


## Article keys and proofs

Each [article declaration](lean/LatticeFiltration/Claims.lean) states the
hypotheses and conclusion in full. Select the key to open the corresponding
page of the paper, the alias to see the statement, or the primary theorem
to inspect the proof.

| Article key | Lean alias | Primary theorem |
| --- | --- | --- |
| [coefficient-parity](revision/root-tower.pdf#page=6) | [`sieve_coefficient_parity`](lean/LatticeFiltration/Claims.lean#L14) | [`Sieve.Lines.parity_lattice`](lean/LatticeFiltration/Sieve/Lines.lean#L21) |
| [prefix-axis](revision/root-tower.pdf#page=6) | [`sieve_prefix_axis`](lean/LatticeFiltration/Claims.lean#L21) | [`Sieve.Lines.prefix_axis`](lean/LatticeFiltration/Sieve/Lines.lean#L58) |
| [first-axis](revision/root-tower.pdf#page=6) | [`sieve_first_axis`](lean/LatticeFiltration/Claims.lean#L27) | [`Sieve.Lines.complete_axis`](lean/LatticeFiltration/Sieve/Lines.lean#L63) |
| [mersenne-run](revision/root-tower.pdf#page=4) | [`sieve_mersenne_run`](lean/LatticeFiltration/Claims.lean#L34) | [`Sieve.Walker.probability_run_iff`](lean/LatticeFiltration/Sieve/Walker.lean#L194) |
| [prefix-lift](revision/root-tower.pdf#page=6) | [`sieve_prefix_lift`](lean/LatticeFiltration/Claims.lean#L41) | [`Sieve.Polynomial.prefix_lift`](lean/LatticeFiltration/Sieve/Polynomial.lean#L42) |
| [quadratic-residue](revision/root-tower.pdf#page=6) | [`sieve_quadratic_residue`](lean/LatticeFiltration/Claims.lean#L48) | [`Sieve.Lines.two_residues`](lean/LatticeFiltration/Sieve/Lines.lean#L75) |
| [euler-obstruction](revision/root-tower.pdf#page=7) | [`sieve_euler_obstruction`](lean/LatticeFiltration/Claims.lean#L56) | [`Sieve.Polynomial.euler_not_power`](lean/LatticeFiltration/Sieve/Polynomial.lean#L127) |
| [euler-live](revision/root-tower.pdf#page=7) | [`sieve_euler_live`](lean/LatticeFiltration/Claims.lean#L61) | [`Sieve.Polynomial.euler_live_prefix`](lean/LatticeFiltration/Sieve/Polynomial.lean#L164) |
| [square-reduction](revision/root-tower.pdf#page=7) | [`sieve_square_reduction`](lean/LatticeFiltration/Claims.lean#L70) | [`Sieve.Repunit.square_iff`](lean/LatticeFiltration/Sieve/Repunit.lean#L26) |
| [nagell-list](revision/root-tower.pdf#page=8) | [`sieve_nagell_list`](lean/LatticeFiltration/Claims.lean#L76) | [`Sieve.Nagell.ramanujan_nagell`](lean/LatticeFiltration/Sieve/Nagell.lean#L50) |
| [quadratic-runs](revision/root-tower.pdf#page=7) | [`sieve_quadratic_runs`](lean/LatticeFiltration/Claims.lean#L83) | [`Sieve.Repunit.all_runs`](lean/LatticeFiltration/Sieve/Repunit.lean#L170) |
| [quadratic-primes](revision/root-tower.pdf#page=7) | [`sieve_quadratic_primes`](lean/LatticeFiltration/Claims.lean#L90) | [`Sieve.Repunit.all_primes`](lean/LatticeFiltration/Sieve/Repunit.lean#L176) |
| [cubic-runs](revision/root-tower.pdf#page=7) | [`sieve_cubic_runs`](lean/LatticeFiltration/Claims.lean#L96) | [`Sieve.Cubic.probability_iff`](lean/LatticeFiltration/Sieve/Cubic.lean#L84) |
| [interval-gates](revision/root-tower.pdf#page=21) | [`sieve_interval_gates`](lean/LatticeFiltration/Claims.lean#L104) | [`Sieve.Circuit.arbitrary_length`](lean/LatticeFiltration/Sieve/ShuklaVedula.lean#L520) |
| [same-state](revision/root-tower.pdf#page=22) | [`sieve_same_state`](lean/LatticeFiltration/Claims.lean#L111) | [`Sieve.Circuit.gate_density`](lean/LatticeFiltration/Sieve/ShuklaVedula.lean#L571) |
| [complement-iff](revision/root-tower.pdf#page=22) | [`sieve_complement_iff`](lean/LatticeFiltration/Claims.lean#L123) | [`Sieve.Complement.exact_length_iff`](lean/LatticeFiltration/Sieve/Complement.lean#L46) |
| [four-terms](revision/root-tower.pdf#page=7) | [`sieve_four_terms`](lean/LatticeFiltration/Claims.lean#L130) | [`Sieve.Lines.four_terms`](lean/LatticeFiltration/Sieve/Lines.lean#L71) |
| [root-excess](revision/root-tower.pdf#page=3) | [`sieve_root_excess`](lean/LatticeFiltration/Claims.lean#L136) | [`Sieve.Walker.recover_excess`](lean/LatticeFiltration/Sieve/Walker.lean#L132) |
| [row-bit](revision/root-tower.pdf#page=3) | [`sieve_row_bit`](lean/LatticeFiltration/Claims.lean#L144) | [`Sieve.MeanSquare.bit_eq`](lean/LatticeFiltration/Sieve/MeanSquare.lean#L179) |
| [ones-prefix](revision/root-tower.pdf#page=4) | [`sieve_ones_prefix`](lean/LatticeFiltration/Claims.lean#L149) | [`Sieve.Walker.all_ones_iff`](lean/LatticeFiltration/Sieve/Walker.lean#L41) |
| [reverse-count](revision/root-tower.pdf#page=4) | [`sieve_reverse_count`](lean/LatticeFiltration/Claims.lean#L155) | [`Sieve.Walker.reconstruct`](lean/LatticeFiltration/Sieve/Walker.lean#L75) |
| [binary-reset](revision/root-tower.pdf#page=5) | [`sieve_binary_reset`](lean/LatticeFiltration/Claims.lean#L162) | [`Sieve.RootTower.weightedJump_reset`](lean/LatticeFiltration/Sieve/RootTower.lean#L45) |
| [integer-span](revision/root-tower.pdf#page=3) | [`sieve_integer_span`](lean/LatticeFiltration/Claims.lean#L168) | [`Sieve.RootTower.jump_span_iff`](lean/LatticeFiltration/Sieve/RootTower.lean#L213) |
| [period-mean](revision/root-tower.pdf#page=5) | [`sieve_period_mean`](lean/LatticeFiltration/Claims.lean#L174) | [`Sieve.RootTower.integral_period_mean_iff`](lean/LatticeFiltration/Sieve/RootTower.lean#L317) |
| [last-class](revision/root-tower.pdf#page=5) | [`sieve_last_class`](lean/LatticeFiltration/Claims.lean#L180) | [`Sieve.RootTower.final_indicator_iff`](lean/LatticeFiltration/Sieve/RootTower.lean#L323) |
| [project-pair](revision/root-tower.pdf#page=10) | [`sieve_project_pair`](lean/LatticeFiltration/Claims.lean#L186) | [`Sieve.RootTower.schur_identity`](lean/LatticeFiltration/Sieve/RootTower.lean#L247) |
| [parity-plane](revision/root-tower.pdf#page=10) | [`sieve_parity_plane`](lean/LatticeFiltration/Claims.lean#L192) | [`Sieve.RootTower.parity_test_iff`](lean/LatticeFiltration/Sieve/RootTower.lean#L151) |
| [refinement-gain](revision/root-tower.pdf#page=11) | [`sieve_refinement_gain`](lean/LatticeFiltration/Claims.lean#L199) | [`Sieve.RootTower.refinement_difference`](lean/LatticeFiltration/Sieve/RootTower.lean#L340) |
| [refinement-order](revision/root-tower.pdf#page=11) | [`sieve_refinement_order`](lean/LatticeFiltration/Claims.lean#L207) | [`Sieve.RootTower.refinement_order`](lean/LatticeFiltration/Sieve/RootTower.lean#L361) |
| [origin-labels](revision/root-tower.pdf#page=20) | [`sieve_origin_labels`](lean/LatticeFiltration/Claims.lean#L215) | [`Sieve.Walsh.origin_bijection`](lean/LatticeFiltration/Sieve/Origins.lean#L159) |
| [flag-success](revision/root-tower.pdf#page=20) | [`sieve_flag_success`](lean/LatticeFiltration/Claims.lean#L224) | [`Sieve.Preparation.success`](lean/LatticeFiltration/Sieve/Preparation.lean#L106) |
| [flag-state](revision/root-tower.pdf#page=20) | [`sieve_flag_state`](lean/LatticeFiltration/Claims.lean#L230) | [`Sieve.Preparation.conditional_state`](lean/LatticeFiltration/Sieve/Preparation.lean#L113) |
| [observed-origins](revision/root-tower.pdf#page=22) | [`sieve_observed_origins`](lean/LatticeFiltration/Claims.lean#L239) | [`Sieve.Walker.observed_gate_origins`](lean/LatticeFiltration/Sieve/Walker.lean#L94) |
| [walsh-readout](revision/root-tower.pdf#page=23) | [`sieve_walsh_readout`](lean/LatticeFiltration/Claims.lean#L250) | [`Sieve.Preparation.conditional_readout`](lean/LatticeFiltration/Sieve/Preparation.lean#L178) |
| [sieve-sign](revision/root-tower.pdf#page=23) | [`sieve_sign`](lean/LatticeFiltration/Claims.lean#L258) | [`Sieve.Preparation.parity_readout`](lean/LatticeFiltration/Sieve/Preparation.lean#L214) |
| [population-family](revision/root-tower.pdf#page=13) | [`sieve_population_family`](lean/LatticeFiltration/Claims.lean#L269) | [`LatticeFiltration.PopulationCounts.unlabelled_iff`](lean/LatticeFiltration/PopulationCounts.lean#L93) |
| [primitive-counts](revision/root-tower.pdf#page=13) | [`sieve_primitive_counts`](lean/LatticeFiltration/Claims.lean#L277) | [`Sieve.Recovery.primitive`](lean/LatticeFiltration/Sieve/Recovery.lean#L15) |
| [scale-reading](revision/root-tower.pdf#page=13) | [`sieve_scale_reading`](lean/LatticeFiltration/Claims.lean#L283) | [`LatticeFiltration.PopulationCounts.reading_iff`](lean/LatticeFiltration/PopulationCounts.lean#L114) |
| [ticket-quotient](revision/root-tower.pdf#page=13) | [`sieve_ticket_quotient`](lean/LatticeFiltration/Claims.lean#L290) | [`Sieve.Recovery.quotient_iff`](lean/LatticeFiltration/Sieve/Recovery.lean#L131) |
| [pair-scale](revision/root-tower.pdf#page=14) | [`sieve_pair_scale`](lean/LatticeFiltration/Claims.lean#L298) | [`Sieve.Recovery.pair_scale_iff`](lean/LatticeFiltration/Sieve/Recovery.lean#L37) |
| [root-gap](revision/root-tower.pdf#page=14) | [`sieve_root_gap`](lean/LatticeFiltration/Claims.lean#L308) | [`Sieve.Recovery.row_recovery`](lean/LatticeFiltration/Sieve/Recovery.lean#L62) |
| [arrival-three](revision/root-tower.pdf#page=14) | [`sieve_arrival_three`](lean/LatticeFiltration/Claims.lean#L318) | [`Sieve.Recovery.arrival_three_unique`](lean/LatticeFiltration/Sieve/Recovery.lean#L268) |
| [tied-pair](revision/root-tower.pdf#page=14) | [`sieve_tied_pair`](lean/LatticeFiltration/Claims.lean#L323) | [`Sieve.Recovery.ambiguous_five`](lean/LatticeFiltration/Sieve/Recovery.lean#L101) |
| [gap-cutoff](revision/root-tower.pdf#page=14) | [`sieve_gap_cutoff`](lean/LatticeFiltration/Claims.lean#L330) | [`Sieve.Recovery.gap_unique`](lean/LatticeFiltration/Sieve/Recovery.lean#L175) |
| [tied-scale](revision/root-tower.pdf#page=14) | [`sieve_tied_scale`](lean/LatticeFiltration/Claims.lean#L337) | [`Sieve.Recovery.tied_iff`](lean/LatticeFiltration/Sieve/Recovery.lean#L187) |
| [tied-metric](revision/root-tower.pdf#page=14) | [`sieve_tied_metric`](lean/LatticeFiltration/Claims.lean#L345) | [`Sieve.Recovery.tied_metric_unique`](lean/LatticeFiltration/Sieve/Recovery.lean#L224) |
| [arrival-five](revision/root-tower.pdf#page=14) | [`sieve_arrival_five`](lean/LatticeFiltration/Claims.lean#L355) | [`Sieve.Recovery.arrival_five_iff`](lean/LatticeFiltration/Sieve/Recovery.lean#L291) |
| [impossible-tie](revision/root-tower.pdf#page=14) | [`sieve_impossible_tie`](lean/LatticeFiltration/Claims.lean#L361) | [`Sieve.Recovery.impossible_five`](lean/LatticeFiltration/Sieve/Recovery.lean#L304) |
