# What has been checked?

[Manuscript](root-tower.pdf) · [Formal source](lean/LatticeFiltration/Sieve/RootTower.lean) · [Axiom audit](lean/Audit.lean) · [Finite replay](verify_root_tower.py)

The first table covers `Sieve.RootTower`. All 106 public
theorems are in the default build. Pages 3–4 connect the graph to the
arithmetic model and prove the stopping criterion.

## Formal results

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
- Theorem 6 combines a written argument with a finite calculation. Page 19 includes executable code for all 1,113 mesh points. The verifier also checks the large-window margins and the rational recursion bounds.
- Theorem 7 and Proposition 8 have written proofs. Neither uses the mesh calculation. The limits concern varying windows and depths, while Proposition 4a fixes the window.
- Section 8 compares the derivations. Proposition 9 is a written identification of the ratio with a scaled Pearson divergence. The [observable replay](verify_observables.py) checks examples, both gate schedules, the complement test and the coherence comparison independently.
- The Python replay checks one cycle at each depth from 1 through 12, 11 finite examples by direct bit differences and Gram projection, and two gains under refinement. The finite examples do not prove universal statements.

The formal statements concern the specified arithmetic models. The
kernel does not certify the Python implementation, the interpretation of
the stochastic model, priority, or every manuscript claim.
