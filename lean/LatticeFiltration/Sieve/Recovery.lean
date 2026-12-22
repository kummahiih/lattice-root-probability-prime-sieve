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

/-- For an equal pair with count k and degree sum 23k, the first
six divisors already force the cutoff. The degree sum is even. -/
private theorem six_divisors (N k : Nat) (hk : 0 < k)
    (hrow : N / 3 = 2 * k) (hm : degreeSum N = 23 * k) : N = 12 := by
  unfold degreeSum at hm
  obtain ⟨s, rfl⟩ : 2 ∣ k := by omega
  have hr : List.range N =
      [0,1,2,3,4,5] ++ (List.range (N - 6)).map (fun i => 6 + i) := by
    rw [← show List.range 6 = [0,1,2,3,4,5] by rfl, ← List.range_add,
      Nat.add_sub_of_le (by omega)]
  rw [hr, List.map_append, List.sum_append] at hm
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil] at hm
  omega

/-- At arrival 3 the equal roots 1/23
determine the cutoff among divisibility graphs, even without a metric. -/
theorem arrival_three_unique (N : Nat) (h : observed N 3 (1/23) (1/23)) : N = 12 := by
  have pos : 0 < degreeSum N := by
    refine Nat.pos_of_ne_zero fun hz => ?_
    have he := h.1.2
    rw [pairProbability, Rat.natCast_eq_zero_iff.mpr hz, Rat.mul_zero,
      Rat.div_def _ 0, Rat.inv_zero, Rat.mul_zero] at he
    exact (by decide +kernel : (1 / 23 : Rat) * (1 / 23) ≠ 0) he
  have mass (b : Bool)
      (hb : isRoot (pairProbability (joint N 3 b b) (degreeSum N)) (1/23)) :
      degreeSum N = 23 * (reports N 3 b).length := by
    rw [joint, pairs_length, probability_root _ _ pos] at hb
    have e : (1 / 23 : Rat) * degreeSum N = ((reports N 3 b).length : Rat) := by
      rw [hb, Rat.div_mul_cancel (Rat.ne_of_gt (Rat.natCast_pos.mpr pos))]
    apply Rat.natCast_inj.mp
    rw [Rat.natCast_mul, Rat.natCast_ofNat, ← e, ← Rat.mul_assoc,
      show (23 : Rat) * (1 / 23) = 1 by decide +kernel, Rat.one_mul]
  have hr := mass true h.1
  have hd := mass false h.2
  apply six_divisors N (reports N 3 true).length (by omega) _ hr
  exact (equal_pair_iff N 3 _ (by decide) (by decide)).mp ⟨rfl, by omega⟩

end Sieve.Recovery
