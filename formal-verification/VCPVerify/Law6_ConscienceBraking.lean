/-
  Law6_ConscienceBraking.lean (Foundational Monograph Root Layer)
  Foundational Monograph SSOT: formal-verification/

  Machine-checked proofs aligned 1:1 with the Monograph Root SSOT:
  1. Theorem 1A (`finite_sample_compact_support_variance_ceiling` & `compact_support_tight_witness`):
     Across ANY finite sample `xs : List Int` with compact-support braking `|x| <= theta_dead`
     (`theta_dead >= 0`), the exact cleared-denominator sample variance satisfies
     `n * sum(x^2) - (sum x)^2 <= n^2 * theta_dead^2` (i.e., `Var(xs) <= theta_dead^2`) unconditionally.
  2. Theorem 1B (`monograph_soft_penalty_breaches_safety` & Gate 1 sign countermodel):
     For ANY finite linear soft-penalty controller `J_soft(u) = r_arb * u - c_q * u^2 - lambda_soft * max(0, u - u_safe)`
     with `c_q > 0, 0 <= lambda_soft < +inf`, once `r_arb > lambda_soft + 2 * c_q * u_safe`,
     every safe action `u <= u_safe` is strictly dominated by `u_safe + delta > u_safe`.
  3. Theorem 2 (`five_gate_bottleneck_iff`, `arbitrary_series_gates_bottleneck_iff`,
     `any_zero_gate_vetoes_redefinition`):
     Proves Liebig's non-compensatory minimum both for the canonical 5-stage mind relay
     and by induction for ANY arbitrary finite chain of series stages (`List Int`).
  4. Cold-Structure, Warm-Placement Full Zero-Dissipation Closure (`cold_structure_warm_placement_full_closure_iff`
     & `zero_cancellation_alone_permits_positive_recoil_countermodel`):
     Proves across ANY finite organization `nodes : List (Int × Int)` with `v_i = s_i - rho_i` (`rho_i >= 0`)
     that non-negative forward work, zero cross-node explicit cancellation (`Delta W_m = 0`), AND zero
     intra-node recoil loss (`sum v_i = sum s_i`) hold IF AND ONLY IF `forall i, s_i >= 0` AND `forall i, rho_i = 0`.
-/

import VCPVerify.VCPCore

namespace Law6ConscienceBraking

open VCPCore

def iabs (x : Int) : Int :=
  if x ≥ 0 then x else -x

def imax (a b : Int) : Int :=
  if a ≥ b then a else b

def imin (a b : Int) : Int :=
  if a ≤ b then a else b

-- ============================================================================
-- 1. Theorem 1A: Compact-Support Variance Ceiling (`Var(DeltaX) <= theta_dead^2`)
-- ============================================================================

theorem mul_self_le_mul_self_of_nonneg (a b : Int) (ha : 0 ≤ a) (hab : a ≤ b) :
    a * a ≤ b * b := by
  have hb : 0 ≤ b := by omega
  have h1 : a * a ≤ a * b := Int.mul_le_mul_of_nonneg_left hab ha
  have h2 : a * b ≤ b * b := Int.mul_le_mul_of_nonneg_right hab hb
  omega

theorem sq_le_theta_sq_of_abs_le (dx thetaDead : Int)
    (_h_th : 0 ≤ thetaDead) (h_supp : iabs dx ≤ thetaDead) :
    dx * dx ≤ thetaDead * thetaDead := by
  unfold iabs at h_supp
  by_cases h_pos : dx ≥ 0
  · simp [h_pos] at h_supp
    exact mul_self_le_mul_self_of_nonneg dx thetaDead h_pos h_supp
  · have h_neg_nonneg : 0 ≤ -dx := by omega
    have h_neg_le : -dx ≤ thetaDead := by simp [h_pos] at h_supp; omega
    have h_sq := mul_self_le_mul_self_of_nonneg (-dx) thetaDead h_neg_nonneg h_neg_le
    have h_eq : (-dx) * (-dx) = dx * dx := by rw [Int.neg_mul_neg]
    omega

def sumInt : List Int → Int
  | []      => 0
  | x :: xs => x + sumInt xs

def sumSqInt : List Int → Int
  | []      => 0
  | x :: xs => x * x + sumSqInt xs

theorem sq_nonneg (a : Int) : 0 ≤ a * a := by
  by_cases ha : 0 ≤ a
  · exact Int.mul_nonneg ha ha
  · have hneg : 0 ≤ -a := by omega
    have h := Int.mul_nonneg hneg hneg
    rw [Int.neg_mul_neg] at h
    exact h

theorem sumSqInt_le_len_mul_theta_sq (xs : List Int) (thetaDead : Int)
    (h_th : 0 ≤ thetaDead)
    (h_supp : ∀ x ∈ xs, iabs x ≤ thetaDead) :
    sumSqInt xs ≤ (xs.length : Int) * (thetaDead * thetaDead) := by
  induction xs with
  | nil =>
    simp [sumSqInt]
  | cons x tl ih =>
    have hx : x * x ≤ thetaDead * thetaDead :=
      sq_le_theta_sq_of_abs_le x thetaDead h_th (h_supp x (List.mem_cons_self ..))
    have htl : sumSqInt tl ≤ (tl.length : Int) * (thetaDead * thetaDead) :=
      ih (fun u hu => h_supp u (List.mem_cons_of_mem x hu))
    simp only [sumSqInt, List.length_cons, Int.natCast_succ]
    rw [Int.add_mul, Int.one_mul]
    omega

/--
  Genuine Arbitrary-Sample Compact-Support Variance Ceiling (Theorem 1A):
  For ANY finite sample `xs` whose every controllable residual obeys `|x| ≤ thetaDead` (`thetaDead ≥ 0`),
  `n * sum(x^2) - (sum x)^2 ≤ n^2 * thetaDead^2` (exact cleared-denominator form of `Var(xs) ≤ thetaDead^2`).
-/
theorem finite_sample_compact_support_variance_ceiling
    (xs : List Int) (thetaDead : Int)
    (h_th : 0 ≤ thetaDead)
    (h_supp : ∀ x ∈ xs, iabs x ≤ thetaDead) :
    let n : Int := (xs.length : Int)
    n * sumSqInt xs - (sumInt xs) * (sumInt xs) ≤ n * n * (thetaDead * thetaDead) := by
  dsimp only
  have hn_nonneg : 0 ≤ (xs.length : Int) := Int.natCast_nonneg xs.length
  have h_sumsq := sumSqInt_le_len_mul_theta_sq xs thetaDead h_th h_supp
  have h_mul : (xs.length : Int) * sumSqInt xs ≤
      (xs.length : Int) * ((xs.length : Int) * (thetaDead * thetaDead)) :=
    Int.mul_le_mul_of_nonneg_left h_sumsq hn_nonneg
  have h_assoc : (xs.length : Int) * ((xs.length : Int) * (thetaDead * thetaDead)) =
      (xs.length : Int) * (xs.length : Int) * (thetaDead * thetaDead) := by
    rw [Int.mul_assoc]
  have h_mean_sq : 0 ≤ (sumInt xs) * (sumInt xs) := sq_nonneg (sumInt xs)
  omega

theorem compact_support_tight_witness :
    let dx1 := -1; let dx2 := 1; let thetaDead := 1
    iabs dx1 ≤ thetaDead ∧ iabs dx2 ≤ thetaDead ∧
    (dx1 * dx1 + dx2 * dx2) / 2 - ((dx1 + dx2) / 2) * ((dx1 + dx2) / 2) = thetaDead * thetaDead := by
  decide

-- ============================================================================
-- 2. Theorem 1B (Monograph Root): Universal Soft-Penalty Breakdown
--    `J_soft(u) = r_arb * u - c_q * u^2 - lambda_soft * max(0, u - u_safe)`
-- ============================================================================

theorem diff_of_squares (a b : Int) :
    a * a - b * b = (a - b) * (a + b) := by
  rw [Int.sub_mul, Int.mul_add, Int.mul_add, Int.mul_comm b a]
  omega

/--
  Denominator-free scaled Monograph objective `F(x) = 4 * c_q * J_soft(x / (2 * c_q))`:
  `F(x) = 2 * r_arb * x - x^2 - 2 * lambda_soft * max(0, x - x_safe)` where `x = 2 * c_q * u`.
-/
def monographSoftObj (rArb lambdaSoft xSafe x : Int) : Int :=
  2 * rArb * x - x * x - 2 * lambdaSoft * imax 0 (x - xSafe)

/--
  Monograph Theorem 1B: Under `lambdaSoft >= 0` and `rArb > lambdaSoft + xSafe`
  (exact cleared-denominator form of `r_arb > lambda_soft + 2 * c_q * u_safe` for `c_q > 0`),
  EVERY safe action `x <= xSafe` is strictly dominated by `xSafe + 1 > xSafe`!
-/
theorem monograph_soft_penalty_breaches_safety
    (rArb lambdaSoft xSafe x : Int)
    (h_lam_nonneg : lambdaSoft ≥ 0)
    (h_shock : rArb > lambdaSoft + xSafe)
    (h_within_safe : x ≤ xSafe) :
    monographSoftObj rArb lambdaSoft xSafe (xSafe + 1) >
      monographSoftObj rArb lambdaSoft xSafe x := by
  unfold monographSoftObj
  let d : Int := (xSafe + 1) - x
  have hd_pos : d ≥ 1 := by omega
  have h_imax_safe : imax 0 (x - xSafe) = 0 := by unfold imax; omega
  have h_imax_next : imax 0 ((xSafe + 1) - xSafe) = 1 := by unfold imax; omega
  rw [h_imax_safe, h_imax_next]
  have h_lin : 2 * rArb * (xSafe + 1) - 2 * rArb * x = d * (2 * rArb) := by
    dsimp [d]
    rw [Int.sub_mul, Int.mul_comm (xSafe + 1), Int.mul_comm x]
  have h_sq : (xSafe + 1) * (xSafe + 1) - x * x = d * (xSafe + 1 + x) := by
    dsimp [d]
    exact diff_of_squares (xSafe + 1) x
  have h_quad :
      (2 * rArb * (xSafe + 1) - (xSafe + 1) * (xSafe + 1)) -
      (2 * rArb * x - x * x) =
      d * (2 * rArb - (xSafe + 1 + x)) := by
    rw [Int.mul_sub, ← h_lin, ← h_sq]
    omega
  have h_slope : 2 * rArb - (xSafe + 1 + x) ≥ 2 * lambdaSoft + 1 := by omega
  have h_prod : d * (2 * rArb - (xSafe + 1 + x)) ≥ 1 * (2 * lambdaSoft + 1) := by
    have hd_nonneg : 0 ≤ d := by omega
    have h1 : d * (2 * lambdaSoft + 1) ≤ d * (2 * rArb - (xSafe + 1 + x)) :=
      Int.mul_le_mul_of_nonneg_left h_slope hd_nonneg
    have h2 : 1 * (2 * lambdaSoft + 1) ≤ d * (2 * lambdaSoft + 1) :=
      Int.mul_le_mul_of_nonneg_right hd_pos (by omega)
    omega
  omega

/-- Gate 1 Countermodel: Dropping `rArb > lambdaSoft + xSafe` (`rArb = 2 <= 1 + 2`) keeps `x* = xSafe` optimal! -/
theorem drop_monograph_shock_threshold_countermodel :
    (2 ≤ 1 + 2) ∧ monographSoftObj 2 1 2 2 ≥ monographSoftObj 2 1 2 3 := by
  decide

/--
  Bounded-Domain Monograph Theorem 1B (`0 <= xSafe < xMax`):
  Over bounded feasible domain `x ∈ [0, xMax]` with interior safety boundary `0 <= xSafe < xMax`,
  whenever `lambdaSoft >= 0` and `rArb > lambdaSoft + xSafe`, there exists a feasible boundary-breaching
  action `xUnsafe ∈ [0, xMax]` (`xUnsafe > xSafe`) that strictly dominates every safe action `x ∈ [0, xSafe]`.
-/
theorem monograph_soft_penalty_breaches_safety_bounded
    (rArb lambdaSoft xSafe xMax : Int)
    (h_safe_nonneg : 0 ≤ xSafe)
    (h_safe_lt_max : xSafe < xMax)
    (h_lam_nonneg : lambdaSoft ≥ 0)
    (h_shock : rArb > lambdaSoft + xSafe) :
    ∃ xUnsafe : Int,
      0 ≤ xUnsafe ∧ xUnsafe ≤ xMax ∧ xUnsafe > xSafe ∧
      ∀ x : Int, 0 ≤ x → x ≤ xSafe →
        monographSoftObj rArb lambdaSoft xSafe xUnsafe >
          monographSoftObj rArb lambdaSoft xSafe x := by
  refine ⟨xSafe + 1, by omega, by omega, by omega, ?_⟩
  intro x _hx_nonneg hx_le_safe
  exact monograph_soft_penalty_breaches_safety rArb lambdaSoft xSafe x h_lam_nonneg h_shock hx_le_safe

/--
  Dual-Source Arbitrage Part A (Defensive Hoarding Forced Under Scalar Blame):
  Even for a zero-greed honest actor (`rOff = 0`), relative to truthful zero-padding (`xSafe = 0`),
  whenever misplaced lineage-free scalar blame exceeds soft deterrence (`rDef > lambdaSoft`, `lambdaSoft >= 0`),
  truthful reporting `x = 0` is strictly dominated by defensive hoarding `x = 1 > 0`.
-/
theorem defensive_arbitrage_forced_under_scalar_blame
    (rDef lambdaSoft : Int)
    (h_lam_nonneg : lambdaSoft ≥ 0)
    (h_blame : rDef > lambdaSoft) :
    monographSoftObj (0 + rDef) lambdaSoft 0 1 >
      monographSoftObj (0 + rDef) lambdaSoft 0 0 := by
  have h_shock : 0 + rDef > lambdaSoft + 0 := by omega
  exact monograph_soft_penalty_breaches_safety (0 + rDef) lambdaSoft 0 0 h_lam_nonneg h_shock (by omega)

/--
  Dual-Source Arbitrage Part B (Simultaneous Zero-Arbitrage Closure):
  When hard interlocks seal offensive loopholes (`rOff = 0`) AND lineage-bearing causal attribution
  eliminates misplaced blame (`rDef = 0`), EVERY positive hoarding deviation `x >= 1` yields strictly
  lower objective than truthful zero-padding `x = 0` (`F(x) < F(0) = 0`).
-/
theorem dual_source_arbitrage_zero_optimal
    (lambdaSoft x : Int)
    (h_lam_nonneg : lambdaSoft ≥ 0)
    (h_pos_dev : x ≥ 1) :
    monographSoftObj (0 + 0) lambdaSoft 0 x <
      monographSoftObj (0 + 0) lambdaSoft 0 0 := by
  unfold monographSoftObj
  have h_imax_x : imax 0 (x - 0) = x := by unfold imax; omega
  have h_imax_0 : imax 0 ((0 : Int) - 0) = 0 := by unfold imax; omega
  rw [h_imax_x, h_imax_0]
  have h_sq_pos : x * x ≥ 1 := by
    have h1 : 1 * 1 ≤ 1 * x := Int.mul_le_mul_of_nonneg_left h_pos_dev (by omega)
    have h2 : 1 * x ≤ x * x := Int.mul_le_mul_of_nonneg_right h_pos_dev (by omega)
    omega
  have h_pen_nonneg : 2 * lambdaSoft * x ≥ 0 := by
    have h2l : 0 ≤ 2 * lambdaSoft := by omega
    exact Int.mul_nonneg h2l (by omega)
  omega

/-- Gate 1 Countermodels: Dropping either hard interlock (`rOff > 0`) or causal blame immunity (`rDef > 0`) breaks `x* = 0`. -/
theorem dual_source_drop_either_guard_countermodels :
    (monographSoftObj (2 + 0) 1 0 1 > monographSoftObj (2 + 0) 1 0 0) ∧
    (monographSoftObj (0 + 2) 1 0 1 > monographSoftObj (0 + 2) 1 0 0) ∧
    (monographSoftObj (0 + 0) 1 0 1 < monographSoftObj (0 + 0) 1 0 0) := by
  decide

/--
  Exact cleared-denominator rational soft-penalty numerator `q^2 * J_soft(p / q)` for `u = p / q` (`q > 0`):
  `q^2 * (r_arb * (p/q) - c_q * (p/q)^2 - lambda_soft * max(0, p/q - u_safe))`
  `= r_arb * p * q - c_q * p^2 - lambda_soft * q * max(0, p - u_safe * q)`.
  Eliminates any integer-grid discretization gap across arbitrary rational deviations `u = p / q ∈ (0, u_max]`.
-/
def ratSoftObjNum (rArb cq lambdaSoft uSafe p q : Int) : Int :=
  rArb * p * q - cq * p * p - lambdaSoft * q * imax 0 (p - uSafe * q)

/--
  Dual-Source Arbitrage Part C (Exact Autonomous Zero-Arbitrage IFF over Bounded `(0, uMax]`):
  For `cq > 0`, `uMax > 0`, and non-negative dual arbitrage components `rOff ≥ 0, rDef ≥ 0`,
  truthful zero-padding (`u = 0`, `ratSoftObjNum ... 0 q = 0`) strictly dominates EVERY rational
  positive deviation `u = p / q ∈ (0, uMax]` (`q > 0, 0 < p ≤ uMax * q`) uniformly across all
  `lambdaSoft ≥ 0` (autonomous operation including unmonitored `lambdaSoft = 0`)
  IF AND ONLY IF `rOff = 0 ∧ rDef = 0`.
-/
theorem dual_source_autonomous_zero_optimal_iff
    (rOff rDef cq uMax : Int)
    (h_roff : rOff ≥ 0)
    (h_rdef : rDef ≥ 0)
    (h_cq : cq > 0)
    (h_umax : uMax > 0) :
    (∀ lambdaSoft : Int, lambdaSoft ≥ 0 →
      ∀ p q : Int, q > 0 → 0 < p → p ≤ uMax * q →
        ratSoftObjNum (rOff + rDef) cq lambdaSoft 0 p q <
          ratSoftObjNum (rOff + rDef) cq lambdaSoft 0 0 q) ↔
    (rOff = 0 ∧ rDef = 0) := by
  constructor
  · intro h_all
    by_cases h_sum_pos : rOff + rDef > 0
    · let q : Int := 2 * cq
      let p : Int := imin (uMax * q) (rOff + rDef)
      have hq_pos : q > 0 := by dsimp [q]; omega
      have humax_q_pos : uMax * q > 0 := Int.mul_pos h_umax hq_pos
      have hp_pos : 0 < p := by dsimp [p]; unfold imin; omega
      have hp_le_umax : p ≤ uMax * q := by dsimp [p]; unfold imin; omega
      have hp_le_sum : p ≤ rOff + rDef := by dsimp [p]; unfold imin; omega
      have h_neg := h_all 0 (by omega) p q hq_pos hp_pos hp_le_umax
      unfold ratSoftObjNum at h_neg
      have h_imax_p : imax 0 (p - 0 * q) = p := by unfold imax; omega
      have h_imax_0 : imax 0 ((0 : Int) - 0 * q) = 0 := by unfold imax; omega
      rw [h_imax_p, h_imax_0] at h_neg
      have h_factor : (rOff + rDef) * p * q - cq * p * p = (cq * p) * (2 * (rOff + rDef) - p) := by
        dsimp [q]
        calc (rOff + rDef) * p * (2 * cq) - cq * p * p
          _ = ((rOff + rDef) * p) * (cq * 2) - (cq * p) * p := by
              rw [Int.mul_comm 2 cq]
          _ = (((rOff + rDef) * p) * cq) * 2 - (cq * p) * p := by
              rw [← Int.mul_assoc ((rOff + rDef) * p) cq 2]
          _ = (cq * ((rOff + rDef) * p)) * 2 - (cq * p) * p := by
              rw [Int.mul_comm ((rOff + rDef) * p) cq]
          _ = ((cq * p) * (rOff + rDef)) * 2 - (cq * p) * p := by
              rw [Int.mul_comm (rOff + rDef) p, ← Int.mul_assoc cq p (rOff + rDef)]
          _ = (cq * p) * ((rOff + rDef) * 2) - (cq * p) * p := by
              rw [Int.mul_assoc (cq * p) (rOff + rDef) 2]
          _ = (cq * p) * (2 * (rOff + rDef)) - (cq * p) * p := by
              rw [Int.mul_comm (rOff + rDef) 2]
          _ = (cq * p) * (2 * (rOff + rDef) - p) := by
              rw [← Int.mul_sub (cq * p) (2 * (rOff + rDef)) p]
      have hcqp_pos : 0 < cq * p := Int.mul_pos h_cq hp_pos
      have hrem_pos : 0 < 2 * (rOff + rDef) - p := by omega
      have hprod_pos : 0 < (cq * p) * (2 * (rOff + rDef) - p) := Int.mul_pos hcqp_pos hrem_pos
      omega
    · omega
  · rintro ⟨rfl, rfl⟩ lambdaSoft h_lam p q hq hp _hp_le
    unfold ratSoftObjNum
    have h_imax_p : imax 0 (p - 0 * q) = p := by unfold imax; omega
    have h_imax_0 : imax 0 ((0 : Int) - 0 * q) = 0 := by unfold imax; omega
    rw [h_imax_p, h_imax_0]
    have hpp_pos : 0 < p * p := Int.mul_pos hp hp
    have hcq_pp_pos : 0 < cq * p * p := by
      have h1 : 0 < cq * (p * p) := Int.mul_pos h_cq hpp_pos
      rw [← Int.mul_assoc] at h1
      exact h1
    have h_pen_nonneg : 0 ≤ lambdaSoft * q * p := by
      have h_lq : 0 ≤ lambdaSoft * q := Int.mul_nonneg h_lam (by omega)
      exact Int.mul_nonneg h_lq (by omega)
    omega

-- ============================================================================
-- 3. Theorem 2: Series-Gate Non-Compensatory Minimum (5D & Arbitrary-K Stages)
-- ============================================================================

def min5 (c1 c2 c3 c4 c5 : Int) : Int :=
  imin c1 (imin c2 (imin c3 (imin c4 c5)))

theorem five_gate_bottleneck_iff (J c1 c2 c3 c4 c5 : Int) :
    (J ≤ c1 ∧ J ≤ c2 ∧ J ≤ c3 ∧ J ≤ c4 ∧ J ≤ c5) ↔ J ≤ min5 c1 c2 c3 c4 c5 := by
  unfold min5 imin
  omega

/-- Arbitrary-K series stage bound predicate (eliminates fixed-5 overfitting). -/
def AllStagesBound (J : Int) : List Int → Prop
  | []      => True
  | c :: tl => J ≤ c ∧ AllStagesBound J tl

def listStageMin (c0 : Int) : List Int → Int
  | []      => c0
  | c :: tl => imin c (listStageMin c0 tl)

/-- Inductive proof that ANY finite chain of series gates reduces to its minimum capacity. -/
theorem arbitrary_series_gates_bottleneck_iff (J c0 : Int) (tl : List Int) :
    (J ≤ c0 ∧ AllStagesBound J tl) ↔ J ≤ listStageMin c0 tl := by
  induction tl with
  | nil =>
    simp [AllStagesBound, listStageMin]
  | cons c rest ih =>
    unfold AllStagesBound listStageMin imin
    constructor
    · rintro ⟨hc0, hc, hrest⟩
      have h_sub : J ≤ listStageMin c0 rest := ih.mp ⟨hc0, hrest⟩
      omega
    · intro h_min
      have h_pair : J ≤ c ∧ J ≤ listStageMin c0 rest := by omega
      rcases ih.mpr h_pair.2 with ⟨hc0, hrest⟩
      exact ⟨hc0, h_pair.1, hrest⟩

theorem any_zero_gate_vetoes_redefinition (J c1 c2 c3 c4 c5 : Int)
    (h_nonneg : J ≥ 0)
    (h_gates : J ≤ min5 c1 c2 c3 c4 c5)
    (h_zero : c1 = 0 ∨ c2 = 0 ∨ c3 = 0 ∨ c4 = 0 ∨ c5 = 0) :
    J = 0 := by
  unfold min5 imin at h_gates
  omega

theorem linear_sum_falsely_compensates_zero_conscience :
    min5 90 90 90 90 90 = 90 ∧
    min5 90 0 90 95 90 = 0 ∧
    (90 + 0 + 90 + 95 + 90) = 365 := by
  decide

-- ============================================================================
-- 4. Cold-Structure, Warm-Placement Full Zero-Dissipation Transition Closure
--    `v_{i,m} = s_{i,m} - rho_{i,m}` (`rho_{i,m} >= 0`)
-- ============================================================================

def netWork : List (Int × Int) → Int
  | []              => 0
  | (s, rho) :: tl  => (s - rho) + netWork tl

def intrinsicSum : List (Int × Int) → Int
  | []              => 0
  | (s, _rho) :: tl => s + intrinsicSum tl

def actionL1 : List (Int × Int) → Int
  | []              => 0
  | (s, rho) :: tl  => iabs (s - rho) + actionL1 tl

theorem actionL1_nonneg (nodes : List (Int × Int)) :
    0 ≤ actionL1 nodes := by
  induction nodes with
  | nil => simp [actionL1]
  | cons p tl ih =>
    rcases p with ⟨s, rho⟩
    simp only [actionL1]
    unfold iabs
    omega

theorem netWork_le_actionL1 (nodes : List (Int × Int)) :
    netWork nodes ≤ actionL1 nodes := by
  induction nodes with
  | nil => simp [netWork, actionL1]
  | cons p tl ih =>
    rcases p with ⟨s, rho⟩
    simp only [netWork, actionL1]
    unfold iabs
    omega

theorem netWork_le_intrinsicSum (nodes : List (Int × Int))
    (h_rho : ∀ p ∈ nodes, 0 ≤ p.2) :
    netWork nodes ≤ intrinsicSum nodes := by
  induction nodes with
  | nil => simp [netWork, intrinsicSum]
  | cons p tl ih =>
    rcases p with ⟨s, rho⟩
    have hp : 0 ≤ rho := h_rho (s, rho) (List.mem_cons_self ..)
    have htl : netWork tl ≤ intrinsicSum tl :=
      ih (fun q hq => h_rho q (List.mem_cons_of_mem (s, rho) hq))
    simp only [netWork, intrinsicSum]
    omega

theorem netWork_eq_intrinsicSum_iff_zero_recoil (nodes : List (Int × Int))
    (h_rho : ∀ p ∈ nodes, 0 ≤ p.2) :
    netWork nodes = intrinsicSum nodes ↔ ∀ p ∈ nodes, p.2 = 0 := by
  induction nodes with
  | nil =>
    simp [netWork, intrinsicSum]
  | cons p tl ih =>
    rcases p with ⟨s, rho⟩
    have hp : 0 ≤ rho := h_rho (s, rho) (List.mem_cons_self ..)
    have htl_rho : ∀ q ∈ tl, 0 ≤ q.2 :=
      fun q hq => h_rho q (List.mem_cons_of_mem (s, rho) hq)
    have htl_le : netWork tl ≤ intrinsicSum tl := netWork_le_intrinsicSum tl htl_rho
    have h_ih := ih htl_rho
    simp only [netWork, intrinsicSum]
    constructor
    · intro h_eq
      have h_rho_zero : rho = 0 := by omega
      have h_tl_eq : netWork tl = intrinsicSum tl := by omega
      intro q hq
      rcases List.mem_cons.mp hq with rfl | hq_tl
      · exact h_rho_zero
      · exact h_ih.mp h_tl_eq q hq_tl
    · intro h_all
      have h_rho_zero : rho = 0 := h_all (s, rho) (List.mem_cons_self ..)
      have h_tl_zero : ∀ q ∈ tl, q.2 = 0 :=
        fun q hq => h_all q (List.mem_cons_of_mem (s, rho) hq)
      have h_tl_eq : netWork tl = intrinsicSum tl := h_ih.mpr h_tl_zero
      omega

theorem actionL1_eq_netWork_iff_all_net_nonneg (nodes : List (Int × Int)) :
    actionL1 nodes = netWork nodes ↔ ∀ p ∈ nodes, 0 ≤ p.1 - p.2 := by
  induction nodes with
  | nil =>
    simp [actionL1, netWork]
  | cons p tl ih =>
    rcases p with ⟨s, rho⟩
    have htl_le : netWork tl ≤ actionL1 tl := netWork_le_actionL1 tl
    have hv_le : s - rho ≤ iabs (s - rho) := by unfold iabs; omega
    simp only [actionL1, netWork]
    constructor
    · intro h_eq
      have hv_eq : iabs (s - rho) = s - rho := by omega
      have htl_eq : actionL1 tl = netWork tl := by omega
      have hv_nonneg : 0 ≤ s - rho := by unfold iabs at hv_eq; omega
      intro q hq
      rcases List.mem_cons.mp hq with rfl | hq_tl
      · exact hv_nonneg
      · exact ih.mp htl_eq q hq_tl
    · intro h_all
      have hv_nonneg : 0 ≤ s - rho := h_all (s, rho) (List.mem_cons_self ..)
      have hv_eq : iabs (s - rho) = s - rho := by unfold iabs; omega
      have htl_nonneg : ∀ q ∈ tl, 0 ≤ q.1 - q.2 :=
        fun q hq => h_all q (List.mem_cons_of_mem (s, rho) hq)
      have htl_eq : actionL1 tl = netWork tl := ih.mpr htl_nonneg
      omega

/--
  Cold-Structure, Warm-Placement Full Zero-Dissipation Closure IFF:
  Across ANY finite organization `nodes` with `v_i = s_i - rho_i` and `rho_i >= 0`,
  achieving non-negative forward work (`0 <= netWork`), zero cross-node explicit cancellation
  (`actionL1 - |netWork| = 0`), AND zero intra-node recoil loss (`netWork = intrinsicSum`)
  holds IF AND ONLY IF structure is orthogonal (`forall i, s_i >= 0`) AND counter-recoil is zero (`forall i, rho_i = 0`).
-/
theorem cold_structure_warm_placement_full_closure_iff (nodes : List (Int × Int))
    (h_rho : ∀ p ∈ nodes, 0 ≤ p.2) :
    (0 ≤ netWork nodes ∧
     actionL1 nodes - iabs (netWork nodes) = 0 ∧
     netWork nodes = intrinsicSum nodes) ↔
    ((∀ p ∈ nodes, 0 ≤ p.1) ∧ (∀ p ∈ nodes, p.2 = 0)) := by
  have h_recoil_iff := netWork_eq_intrinsicSum_iff_zero_recoil nodes h_rho
  have h_l1_iff := actionL1_eq_netWork_iff_all_net_nonneg nodes
  constructor
  · rintro ⟨h_net_nonneg, h_cancel_zero, h_no_loss⟩
    have h_abs_net : iabs (netWork nodes) = netWork nodes := by unfold iabs; omega
    have h_l1_eq : actionL1 nodes = netWork nodes := by omega
    have h_net_each := h_l1_iff.mp h_l1_eq
    have h_zero_rho := h_recoil_iff.mp h_no_loss
    refine ⟨?_, h_zero_rho⟩
    intro p hp
    have h1 := h_net_each p hp
    have h2 := h_zero_rho p hp
    omega
  · rintro ⟨h_s_nonneg, h_rho_zero⟩
    have h_no_loss : netWork nodes = intrinsicSum nodes := h_recoil_iff.mpr h_rho_zero
    have h_net_each : ∀ p ∈ nodes, 0 ≤ p.1 - p.2 := by
      intro p hp
      have hs := h_s_nonneg p hp
      have hr := h_rho_zero p hp
      omega
    have h_l1_eq : actionL1 nodes = netWork nodes := h_l1_iff.mpr h_net_each
    have h_l1_nn : 0 ≤ actionL1 nodes := actionL1_nonneg nodes
    have h_net_nn : 0 ≤ netWork nodes := by omega
    have h_abs_net : iabs (netWork nodes) = netWork nodes := by unfold iabs; omega
    refine ⟨h_net_nn, by omega, h_no_loss⟩

/--
  Gate 1 Non-Redundancy Countermodel (`s = (5, 4), rho = (2, 1)`):
  Dropping the intra-node zero-recoil-loss requirement `netWork = intrinsicSum` allows positive recoil
  (`rho = (2, 1) != (0, 0)`) to satisfy `Delta W_m = 0` while forfeiting effective output (`6 < 9`).
-/
theorem zero_cancellation_alone_permits_positive_recoil_countermodel :
    let nodes : List (Int × Int) := [(5, 2), (4, 1)]
    0 ≤ netWork nodes ∧
    actionL1 nodes - iabs (netWork nodes) = 0 ∧
    netWork nodes < intrinsicSum nodes := by
  decide

#print axioms mul_self_le_mul_self_of_nonneg
#print axioms sq_le_theta_sq_of_abs_le
#print axioms sq_nonneg
#print axioms sumSqInt_le_len_mul_theta_sq
#print axioms finite_sample_compact_support_variance_ceiling
#print axioms compact_support_tight_witness
#print axioms diff_of_squares
#print axioms monograph_soft_penalty_breaches_safety
#print axioms drop_monograph_shock_threshold_countermodel
#print axioms monograph_soft_penalty_breaches_safety_bounded
#print axioms defensive_arbitrage_forced_under_scalar_blame
#print axioms dual_source_arbitrage_zero_optimal
#print axioms dual_source_drop_either_guard_countermodels
#print axioms dual_source_autonomous_zero_optimal_iff
#print axioms five_gate_bottleneck_iff
#print axioms arbitrary_series_gates_bottleneck_iff
#print axioms any_zero_gate_vetoes_redefinition
#print axioms linear_sum_falsely_compensates_zero_conscience
#print axioms actionL1_nonneg
#print axioms netWork_le_actionL1
#print axioms netWork_le_intrinsicSum
#print axioms netWork_eq_intrinsicSum_iff_zero_recoil
#print axioms actionL1_eq_netWork_iff_all_net_nonneg
#print axioms cold_structure_warm_placement_full_closure_iff
#print axioms zero_cancellation_alone_permits_positive_recoil_countermodel

end Law6ConscienceBraking
