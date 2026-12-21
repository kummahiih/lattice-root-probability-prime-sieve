# What has been checked?

[Manuscript](root-tower.pdf) · [Formal source](lean/LatticeFiltration/Sieve/RootTower.lean) · [Axiom audit](lean/Audit.lean) · [Finite replay](verify_root_tower.py)

The Lean identifiers below belong to `Sieve.RootTower`. All 20 public
theorems are in the default build. The proof of the connection between
the graph and the arithmetic model is on page 3 of the paper.

## Formal results

| Claim in the paper | Lean declarations | Scope |
| --- | --- | --- |
| §1a, equation (2) | `weightedJump_mod`, `mersenne_before_reset`, `weightedJump_reset` | Differences of actual floor bits at successive integers, at every depth. The integer argument is the predecessor of the cofactor. |
| §1, Proposition 1 | `compress_iff`, `dyadic_compress`, `JumpSpan.congruence`, `jump_span_iff` | Equivalence of the recursively generated integral span and a single divisibility condition. The identification with measured columns is proved in the paper. |
| §1a, Corollary 1a | `period_sum`, `integral_period_mean_iff`, `final_indicator_iff` | Sum over a complete cycle, membership via integral mean, and exactly which multiples of the last indicator belong. The quotient group interpretation follows in the text. |
| §§2–3, Theorem 3 and Corollary 4 | `pair_lower_bound`, `pair_witnesses`, `pair_test_iff`, `parity_test_iff` | Two-dimensional minimum and determinant comparison, including the final bound of four. The local model uses positive, ordered integer weights after common scaling. |
| §3, compression | `diagonal_lift`, `contrast_kernel`, `schur_identity`, `compression_equal_iff` | Lift, kernel, completion of the square and the equal-split identity. Orthogonal projection over the reals is justified in the paper. |
| §3a, Proposition 4a | `refinement_difference`, `refinement_order` | Exact change, monotonicity and equality criterion for the rational reciprocal recursion. The list stores all intervening weights, excluding the initial and final weights. The consequence for survival uses Corollary 4. |

## Other evidence

- The graph interpretation, Lemma 2, the global ordering and the passage to the canonical filtration in Theorem 3, the survival criterion for the entire flag and Proposition 5 have written proofs.
- Theorem 6 combines a written argument with a finite calculation. Page 12 includes executable code for all 1,113 mesh points. The verifier also checks the large-window margins and the rational recursion bounds.
- Theorem 7 and Proposition 8 have written proofs. Neither uses the mesh calculation. The limits concern varying windows and depths, while Proposition 4a fixes the window.
- The Python replay checks one cycle at each depth from 1 through 12, 11 finite examples by direct bit differences and Gram projection, and two gains under refinement. The finite examples do not prove universal statements.

The formal statements concern the specified arithmetic models. The
kernel does not certify the Python implementation, the interpretation of
the stochastic model, priority, or every manuscript claim.
