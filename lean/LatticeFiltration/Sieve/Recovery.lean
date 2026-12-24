import LatticeFiltration.PopulationCounts
import LatticeFiltration.Sieve.Walker

/-!
Denominator recovery for the two reports of a single arrival. We use
the same unconditional pair probabilities as in Section 1. The integer
tests describe the excess constraint alone. Graph examples use the
divisor sum for the number of oriented edges.
-/
namespace Sieve.Recovery
open LatticeFiltration.PopulationCounts Sieve.MeanSquare Sieve.Walker

/-- The primitive population and all its counts have no common divisor
other than one. Dividing them together would give a smaller fitting size. -/
theorem primitive (ps : List Root) (g : Nat) (hg : g ∣ base ps)
    (hc : ∀ p ∈ ps, g ∣ count p (base ps)) : g = 1 := by
  obtain ⟨m, hm⟩ := hg
  have pos := base_pos ps
  rw [hm] at pos
  have gp := Nat.pos_of_dvd_of_pos (Nat.dvd_mul_right g m) pos
  have mp := (Nat.mul_pos_iff_of_pos_left gp).mp pos
  have fits := (fits_iff ps _).mpr (Nat.dvd_refl (base ps))
  have small : Fits ps m := by
    intro p hp
    obtain ⟨a, ha⟩ := hc p hp
    have e := (count_iff p (fits p hp) 1 _).mpr rfl
    rw [Nat.mul_one, Nat.mul_one, ha, hm] at e
    rw [Nat.mul_left_comm p.den, Nat.mul_left_comm p.num] at e
    exact ⟨a, Nat.mul_left_cancel gp e⟩
  have bound := Nat.le_of_dvd mp ((fits_iff ps m).mp small)
  have : g ≤ 1 := Nat.le_of_mul_le_mul_right (by rwa [← hm, Nat.one_mul]) mp
  omega

/-- A tie passes the sieve excess test at every scale. Otherwise the
primitive pair must differ by one and the population must be primitive.
The additive test also rejects a reversed pair of counts. -/
theorem pair_scale_iff (ps : List Root) (r d : Root) (hr : r ∈ ps) (hd : d ∈ ps)
    (k : Nat) (hk : 0 < k) :
    (count r (base ps * k) = count d (base ps * k) ∨
     count r (base ps * k) = count d (base ps * k) + 1) ↔
    count r (base ps) = count d (base ps) ∨
      (count r (base ps) = count d (base ps) + 1 ∧ k = 1) := by
  have fit := (fits_iff ps _).mpr (Nat.dvd_refl (base ps))
  have scaled (p : Root) (hp : p ∈ ps) :
      count p (base ps * k) = count p (base ps) * k := by
    have e := (count_iff p (fit p hp) k _).mpr rfl
    apply (count_iff p (fit p hp) k _).mp
    exact Nat.mul_div_cancel' ⟨_, e.symm⟩
  rw [scaled r hr, scaled d hd, Nat.mul_right_cancel_iff hk]
  apply or_congr_right
  constructor
  · intro h
    have prod : (count r (base ps) - count d (base ps)) * k = 1 := by
      rw [Nat.mul_sub_right_distrib, h, Nat.add_sub_cancel_left]
    have one := Nat.eq_one_of_mul_eq_one_left prod
    exact ⟨by simpa [one] using h, one⟩
  · rintro ⟨h, rfl⟩
    simpa using h

/-- Exact nonnegative roots agree precisely on even rows. On odd rows
the reciprocal of the positive root gap recovers the normalization. -/
theorem row_recovery (N n L : Nat) (hn : 3 ≤ n) (ho : n % 2 = 1)
    (hL : 0 < L) (x y : Rat)
    (hx : isRoot (pairProbability (joint N n true true) L) x)
    (hy : isRoot (pairProbability (joint N n false false) L) y) :
    (x = y ↔ N / n % 2 = 0) ∧ (y < x ↔ N / n % 2 = 1) ∧
      (y < x → (L : Rat) = 1 / (x - y)) := by
  obtain ⟨hr, hd⟩ := report_counts N n hn ho
  simp only [joint, pairs_length, hr, hd] at hx hy
  have e := recover_excess _ _ L hL (by omega) x y hx hy
  rw [row_excess] at e
  have pos := Rat.natCast_pos.mpr hL
  have gap : y < x ↔ N / n % 2 = 1 := by
    rw [Rat.lt_iff_sub_pos, ← Rat.mul_pos_iff_of_pos_left pos, e, Rat.natCast_pos]
    omega
  refine ⟨?_, gap, ?_⟩
  · rw [← Rat.natCast_eq_zero_iff, ← e, Rat.mul_eq_zero]
    grind
  · intro h
    rw [gap.mp h] at e
    have unit : (L : Rat) * (x - y) = 1 := by simpa using e
    rw [← unit, Rat.mul_div_cancel (Rat.ne_of_gt ((Rat.lt_iff_sub_pos y x).mp h))]

/-- Twice the count of larger multiples over all possible divisors. -/
def degreeSum (N : Nat) : Nat :=
  2 * ((List.range N).map (fun i => N / (i + 1) - 1)).sum

def observed (N n : Nat) (x y : Rat) : Prop :=
  isRoot (pairProbability (joint N n true true) (degreeSum N)) x ∧
  isRoot (pairProbability (joint N n false false) (degreeSum N)) y

/-- Ordered here as retained, deleted at each arrival. -/
theorem cutoff_twelve :
    degreeSum 12 = 46 ∧ observed 12 7 (1/46) 0 ∧
    observed 12 5 (1/46) (1/46) ∧ observed 12 3 (1/23) (1/23) := by
  unfold observed isRoot
  decide +kernel

/-- Even for the same arrival in actual graphs, equal positive roots
need not identify the degree sum if the cutoff was lost. -/
theorem ambiguous_five :
    degreeSum 12 = 46 ∧ degreeSum 20 = 92 ∧
    observed 12 5 (1/46) (1/46) ∧ observed 20 5 (1/46) (1/46) := by
  unfold observed isRoot
  decide +kernel

/-- For the two labels of arrival 3, the primitive count is one on each
axis. The width-two ticket metric selects the actual population. -/
theorem arrival_three (k : Nat) :
    let p : Root := ⟨1, 23, by decide, by decide⟩
    let B := base [p, p]
    B = 23 ∧ count p B = 1 ∧
      ((1 + count p B * k)^2 = 9 ↔ k = 2) ∧ B * 2 = degreeSum 12 := by
  intro p B
  have hc : count p B = 1 := by decide +revert
  refine ⟨by decide +revert, hc, ?_, by decide +revert⟩
  rw [show 9 = (1 + count p B * 2)^2 by rw [hc], block_iff _ _ _ _ (by decide), hc]
  simp

/-- For a candidate equal pair at a given cutoff, the row must have
exactly twice the proposed count. The degree sum is a separate check. -/
theorem equal_pair_iff (N n h : Nat) (hn : 3 ≤ n) (ho : n % 2 = 1) :
    ((reports N n true).length = h ∧ (reports N n false).length = h) ↔
      N / n = 2 * h := by
  obtain ⟨hr, hd⟩ := report_counts N n hn ho
  rw [hr, hd]
  omega

/-- A measured squared quotient covolume must admit an exact integer
root of the stated width. That root must pass the squared length test. -/
theorem quotient_iff (c k r Q : Nat) (hr : 0 < r) :
    (0 < k ∧ (1 + c*k)^r = Q) ↔
    ∃ L : Nat, L^r = Q ∧ (∀ t : Nat, t^r = Q → t = L) ∧
      ((c = 0 ∧ L = 1 ∧ 0 < k) ∨ (0 < c ∧ 1 < L ∧ c ∣ (L-1) ∧ k = (L-1) / c)) := by
  constructor
  · rintro ⟨hk, hQ⟩
    refine ⟨_, hQ, ?_, (length_iff c _ k).mp ⟨hk, rfl⟩⟩
    exact fun _ ht => (Nat.pow_left_inj (Nat.ne_of_gt hr)).mp (ht.trans hQ.symm)
  · rintro ⟨L, hQ, _, hL⟩
    obtain ⟨hk, he⟩ := (length_iff c L k).mpr hL
    exact ⟨hk, by rwa [he]⟩

/-- Every old divisor contributes at least as much, and the term for 1
increases strictly. This is the degree-sum version of Chapter CCVI's E_strict. -/
theorem degreeSum_strict {N M : Nat} (hN : 0 < N) (lt : N < M) :
    degreeSum N < degreeSum M := by
  have mono (l : List Nat) :
      (l.map (fun i => N / (i + 1) - 1)).sum ≤
      (l.map (fun i => M / (i + 1) - 1)).sum := by
    induction l with
    | nil => exact Nat.le_refl _
    | cons i l ih =>
      simp only [List.map_cons, List.sum_cons]
      exact Nat.add_le_add (Nat.sub_le_sub_right (Nat.div_le_div_right (by omega)) 1) ih
  obtain ⟨t, ht⟩ : ∃ t, List.range N = 0 :: t := by
    cases N with
    | zero => omega
    | succ n => exact ⟨_, List.range_succ_eq_map⟩
  have hm : List.range M = List.range N ++
      (List.range (M-N)).map (fun i => N + i) := by
    rw [← List.range_add, Nat.add_sub_of_le (by omega)]
  unfold degreeSum
  rw [hm, ht, List.map_append, List.sum_append]
  simp only [List.map_cons, List.sum_cons, Nat.zero_add, Nat.div_one]
  have := mono t
  omega

private theorem same_degree {N M : Nat} (hN : 0 < N) (hM : 0 < M)
    (eq : degreeSum N = degreeSum M) : N = M := by
  have lt := @degreeSum_strict N M hN
  have gt := @degreeSum_strict M N hM
  omega

/-- An attainable positive gap identifies even the cutoff. -/
theorem gap_unique {N M n : Nat} {x y : Rat} (hn : 3 ≤ n) (ho : n % 2 = 1)
    (hN : n ≤ N) (hM : n ≤ M) (gap : y < x)
    (a : observed N n x y) (b : observed M n x y) : N = M := by
  have mass (K : Nat) (live : n ≤ K) (obs : observed K n x y) :
      (degreeSum K : Rat) = 1 / (x - y) := by
    have pos := degreeSum_strict (by decide : 0 < 1) (by omega : 1 < K)
    exact (row_recovery K n _ hn ho (by omega) x y obs.1 obs.2).2.2 gap
  exact same_degree (by omega) (by omega) (Rat.natCast_inj.mp
    ((mass N hN a).trans (mass M hM b).symm))

/-- A positive reduced tie occurs precisely when the stationary mass and
the even row length have the same positive integer scale. -/
theorem tied_iff (N n : Nat) (hn : 3 ≤ n) (ho : n % 2 = 1) (p : Root) (hp : 0 < p.num) :
    observed N n ((p.num : Rat) / p.den) ((p.num : Rat) / p.den) ↔
      ∃ k > 0, degreeSum N = p.den * k ∧ N / n = 2 * (p.num * k) := by
  by_cases hz : degreeSum N = 0
  · have pos : 0 < (p.num : Rat) / p.den :=
      Rat.mul_pos (Rat.natCast_pos.mpr hp) (Rat.inv_pos.mpr (Rat.natCast_pos.mpr p.pos))
    constructor
    · intro h
      have he := h.1.2
      rw [pairProbability, Rat.natCast_eq_zero_iff.mpr hz, Rat.mul_zero, Rat.div_def _ 0,
        Rat.inv_zero, Rat.mul_zero] at he
      exact False.elim (Rat.ne_of_gt (Rat.mul_pos pos pos) he)
    · rintro ⟨k, hk, hm, _⟩
      exact False.elim (Nat.ne_of_gt (Nat.mul_pos p.pos hk) (hm.symm.trans hz))
  have read (b : Bool) :
      isRoot (pairProbability (joint N n b b) (degreeSum N)) ((p.num : Rat) / p.den) ↔
      p.den * (reports N n b).length = p.num * degreeSum N := by
    rw [joint, pairs_length, probability_root _ _ (Nat.pos_of_ne_zero hz),
      ← Rat.intCast_natCast p.num, ← Rat.intCast_natCast (reports N n b).length,
      ← Rat.mkRat_eq_div, ← Rat.mkRat_eq_div, Rat.mkRat_eq_iff (Nat.ne_of_gt p.pos) hz,
      ← Int.natCast_mul, ← Int.natCast_mul, Int.ofNat_inj, Nat.mul_comm p.den, eq_comm]
  rw [observed, read, read]
  have scaled (k : Nat) (hm : degreeSum N = p.den * k) (t : Nat) :
      p.den * t = p.num * degreeSum N ↔ t = p.num * k := by
    rw [hm, Nat.mul_left_comm p.num, Nat.mul_left_cancel_iff p.pos]
  constructor
  · intro h
    obtain ⟨k, hm⟩ := (one_iff p _).mp ⟨_, h.1⟩
    have hk := (Nat.mul_pos_iff_of_pos_left p.pos).mp (hm ▸ Nat.pos_of_ne_zero hz)
    exact ⟨k, hk, hm, (equal_pair_iff N n _ hn ho).mp
      ⟨(scaled k hm _).mp h.1, (scaled k hm _).mp h.2⟩⟩
  · rintro ⟨k, _, hm, hrow⟩
    rw [scaled k hm, scaled k hm, equal_pair_iff N n _ hn ho]
    exact hrow

/-- For a fixed positive tie, the width-two ticket measurement distinguishes
all realizing cutoffs. The geometric interpretation of the power is separate. -/
theorem tied_metric_unique {N M n : Nat} (hn : 3 ≤ n) (ho : n % 2 = 1)
    (p : Root) (hp : 0 < p.num)
    (a : observed N n ((p.num : Rat) / p.den) ((p.num : Rat) / p.den))
    (b : observed M n ((p.num : Rat) / p.den) ((p.num : Rat) / p.den))
    (hq : (1 + (reports N n true).length)^2 = (1 + (reports M n true).length)^2) :
    N = M := by
  obtain ⟨s, hs, eN, rN⟩ := (tied_iff N n hn ho p hp).mp a
  obtain ⟨t, ht, eM, rM⟩ := (tied_iff M n hn ho p hp).mp b
  rw [((equal_pair_iff N n _ hn ho).mpr rN).1, ((equal_pair_iff M n _ hn ho).mpr rM).1,
      block_iff _ _ _ _ (by decide)] at hq
  have eq := hq.resolve_left (Nat.ne_of_gt hp)
  have live (K k : Nat) (hk : 0 < k) (hm : degreeSum K = p.den * k) : 0 < K := by
    have pos := Nat.mul_pos p.pos hk
    cases K with
    | zero => rw [show degreeSum 0 = 0 by rfl] at hm; omega
    | succ => omega
  exact same_degree (live N s hs eN) (live M t ht eM) (by rw [eN, eM, eq])

/-- If N ≥ wk, divisor d contributes at least k ⌊w/d⌋ − 1.
Keep the first m terms and move the subtractions to the right. -/
private theorem prefix_bound {N w k m : Nat} (hm : m ≤ N) (hw : w * k ≤ N) :
    2 * (((List.range m).map (fun i => w / (i + 1))).sum * k) ≤ degreeSum N + 2*m := by
  have bound (l : List Nat) :
      (l.map (fun i => w / (i + 1))).sum * k ≤
      (l.map (fun i => N / (i + 1) - 1)).sum + l.length := by
    induction l with
    | nil => simp
    | cons i l ih =>
      have term : w / (i + 1) * k ≤ N / (i + 1) := by
        apply (Nat.le_div_iff_mul_le (by omega : 0 < i + 1)).mpr
        rw [Nat.mul_right_comm]
        exact Nat.le_trans (Nat.mul_le_mul_right k (Nat.div_mul_le_self w _)) hw
      simp only [List.map_cons, List.sum_cons, Nat.add_mul, List.length_cons]
      omega
  have low := bound (List.range m)
  rw [List.length_range] at low
  have hr : List.range N = List.range m ++ (List.range (N - m)).map (fun i => m + i) := by
    rw [← List.range_add, Nat.add_sub_of_le hm]
  unfold degreeSum
  rw [hr, List.map_append, List.sum_append]
  omega

/-- At arrival 3 the equal roots 1/23 determine the cutoff among
divisibility graphs, even without a metric. -/
theorem arrival_three_unique (N : Nat) (h : observed N 3 (1/23) (1/23)) : N = 12 := by
  obtain ⟨k, hk, hm, hr⟩ := (tied_iff N 3 (by decide) (by decide)
    ⟨1, 23, by decide, by decide⟩ (by decide)).mp h
  change degreeSum N = 23 * k at hm
  change N / 3 = 2 * (1 * k) at hr
  obtain ⟨s, rfl⟩ : 2 ∣ k := by unfold degreeSum at hm; omega
  have low := prefix_bound (by omega : 6 ≤ N) (by omega : 12 * s ≤ N)
  change 2 * (29 * s) ≤ degreeSum N + 2 * 6 at low
  exact same_degree (by omega) (by decide) (by rw [cutoff_twelve.1]; omega)

private theorem five_bound (N b : Nat) (hb : 0 < b) (le : b ≤ 46)
    (h : observed N 5 (1 / (b : Rat)) (1 / (b : Rat))) :
    ∃ k, (k = 1 ∨ k = 2) ∧ degreeSum N = b * k ∧ 10 * k ≤ N := by
  obtain ⟨k, hk, hm, hr⟩ := (tied_iff N 5 (by decide) (by decide)
    ⟨1, b, hb, by simp⟩ Nat.zero_lt_one).mp h
  change degreeSum N = b * k at hm
  change N / 5 = 2 * (1 * k) at hr
  have low := prefix_bound (by omega : 10 ≤ N) (by omega : 10 * k ≤ N)
  change 2 * (27 * k) ≤ degreeSum N + 2 * 10 at low
  have := Nat.mul_le_mul_right k le
  exact ⟨k, by omega, hm, by omega⟩

/-- The two witnesses at arrival 5 exhaust the possible graphs. -/
theorem arrival_five_iff (N : Nat) :
    observed N 5 (1/46) (1/46) ↔ N = 12 ∨ N = 20 := by
  constructor
  · intro obs
    obtain ⟨k, hk, hm, hn⟩ := five_bound N 46 (by decide) (by decide) obs
    rcases hk with rfl | rfl
    · exact Or.inl (same_degree (by omega) (by decide) (hm.trans ambiguous_five.1.symm))
    · exact Or.inr (same_degree (by omega) (by decide) (hm.trans ambiguous_five.2.1.symm))
  · rintro (rfl | rfl)
    · exact ambiguous_five.2.2.1
    · exact ambiguous_five.2.2.2

/-- A positive, capacity-compatible tie can have no realizing graph. -/
theorem impossible_five (N : Nat) : ¬ observed N 5 (1/44) (1/44) := by
  intro obs
  obtain ⟨k, hk, hm, hn⟩ := five_bound N 44 (by decide) (by decide) obs
  have mono {i j : Nat} (hi : 0 < i) (h : i ≤ j) : degreeSum i ≤ degreeSum j := by
    rcases Nat.eq_or_lt_of_le h with rfl | lt
    · exact Nat.le_refl _
    · exact Nat.le_of_lt (degreeSum_strict hi lt)
  have d11 : degreeSum 11 = 36 := by decide
  have d12 := ambiguous_five.1
  have d20 := ambiguous_five.2.1
  rcases hk with rfl | rfl
  · by_cases lo : N ≤ 11
    · have := mono (by omega) lo
      omega
    · have := mono (by decide : 0 < 12) (by omega : 12 ≤ N)
      omega
  · have := mono (by decide : 0 < 20) hn
    omega

end Sieve.Recovery
