/-
  ==============================================================================
  Treatise #10 (Monograph Root SSOT):
  Conscience-Driven Five-Dimensional Mind Model:
  Problem Redefinition and Cognitive Extrapolation in Open Complex Giant Systems
  ==============================================================================
  Formalizes the unique cybernetic & mathematical theorems of Treatise #10 on top
  of `VCPCore` and `Law6_ConscienceBraking` (Zero Overfitting):
    1. Section 2.1 Five-Stage Unique Serial Order & Premise-Tagged Cache:
       - `five_stage_unique_serial_order`: `p1 < p2 < p3 < p4 < p5` over `{1..5}`
         uniquely locks `(p1, p2, p3, p4, p5) = (1, 2, 3, 4, 5)`;
       - `missing_brake_before_cache_allows_swap` (Gate 1): omitting `p2 < p3`
         admits `(1, 3, 2, 4, 5)`;
       - `premise_tagged_cache_zero_false_veto`: conditional tuple `⟨path, Π_k⟩`
         suspends automatically under `Π_{k+1} ≠ Π_k`, never false-vetoing viable paths.
    2. Theorem 1(1)–(2) Hard Interlock vs Imperfect Brake Leakage & Soft-Penalty Breakdown:
       - `imperfect_brake_leakage_second_moment_bound`: proves exact mixture bound
         `wIn * xIn^2 + wOut * xOut^2 ≤ wIn * θ^2 + wOut * bMax^2` alongside
         Gate 1 witness where positive leakage `wOut > 0` exceeds `θ^2`;
       - Reuses `Law6ConscienceBraking.monograph_soft_penalty_breaches_safety`.
    3. Theorem 2 Scale-Modulated Non-Compensatory Barrel Minimum Law:
       - Reuses `arbitrary_series_gates_bottleneck_iff` (for arbitrary stage lists)
         and proves `scale_modulated_bandwidth_veto` (`mEff > wMax → c3 = 0 → min5 = 0`).
    4. Theorem 3 Endogenous High-Compute Backfire, Upper-Tail NQD Rarity & Bilevel Coupling:
       - `endogenous_high_compute_backfire`: on unsaturated `[0, u_opt]` (`2*cq*u2 ≤ rArb`),
         higher compute reaching `u2 > u1` strictly raises BOTH proxy score AND physical drain;
       - `upper_tail_nqd_strict_rarity_bound`: proves strict 5-gate rarity `< ∏ p_i` under
         Stage 3–4 upper-tail NQD + conditional non-positive cross-gate dependence, plus
         Gate 1 counterexample `negative_cov_positive_tail_counterexample` proving raw `Cov < 0`
         alone does not force upper-tail `< p^2`!
       - `bilevel_carbon_silicon_necessity`: proves neither pure Carbon nor pure Silicon alone
         covers all macro-scale self-healing gates, whereas `Φ_Human ⊗ A_Silicon` covers all.
-/

import VCPVerify.VCPCore
import VCPVerify.Law6_ConscienceBraking

namespace Treatise10MindModel

open VCPCore
open Law6ConscienceBraking

-- ============================================================================
-- 1. Section 2.1: Five-Stage Unique Serial Precedence & Premise-Tagged Cache
-- ============================================================================

/--
  Section 2.1 Unique Five-Stage Precedence Order:
  Any permutation `(p1, p2, p3, p4, p5)` of `{1, 2, 3, 4, 5}` obeying
  `p1 < p2 < p3 < p4 < p5` is uniquely `(1, 2, 3, 4, 5)`.
-/
theorem five_stage_unique_serial_order (p1 p2 p3 p4 p5 : Int)
    (hb1 : 1 ≤ p1 ∧ p1 ≤ 5) (hb2 : 1 ≤ p2 ∧ p2 ≤ 5)
    (hb3 : 1 ≤ p3 ∧ p3 ≤ 5) (hb4 : 1 ≤ p4 ∧ p4 ≤ 5) (hb5 : 1 ≤ p5 ∧ p5 ≤ 5)
    (h12 : p1 < p2) (h23 : p2 < p3) (h34 : p3 < p4) (h45 : p4 < p5) :
    p1 = 1 ∧ p2 = 2 ∧ p3 = 3 ∧ p4 = 4 ∧ p5 = 5 := by
  omega

/--
  Gate 1 Independence Witness on `Stage 2 < Stage 3`:
  Without `p2 < p3` (braking downhill arbitrage prior to memory retrieval),
  `(1, 3, 2, 4, 5)` satisfies `p1 < {p2,p3,p4,p5}`, `p2 < p4`, `p3 < p4`, `p4 < p5`!
-/
theorem missing_brake_before_cache_allows_swap :
    let (p1, p2, p3, p4, p5) := (1, 3, 2, 4, 5)
    p1 < p2 ∧ p1 < p3 ∧ p2 < p4 ∧ p3 < p4 ∧ p4 < p5 ∧ (p2 ≠ 2) := by
  decide

/-- Premise-tagged conditional cache veto predicate: fires ONLY when `activeRegime = tagRegime`. -/
def taggedCacheVeto (deadInTag : Bool) (tagRegime activeRegime : Nat) : Bool :=
  deadInTag && decide (activeRegime = tagRegime)

/--
  Section 2.1 Stage 3 Premise-Tagged Conditional Cache (`⟨dead-end, Π_k⟩`):
  Whenever Stage 5 shifts regimes (`activeRegime ≠ tagRegime`), legacy cache entries
  automatically suspend (`taggedCacheVeto = false`), never vetoing newly viable paths.
-/
theorem premise_tagged_cache_zero_false_veto (deadInTag : Bool) (tagRegime activeRegime : Nat)
    (h_shift : activeRegime ≠ tagRegime) :
    taggedCacheVeto deadInTag tagRegime activeRegime = false := by
  unfold taggedCacheVeto
  simp [h_shift]

-- ============================================================================
-- 2. Theorem 1(1): Hard Interlock vs Imperfect Biological Brake Leakage Bound
-- ============================================================================

/--
  Theorem 1(1) Tight Second-Moment Bound with Leakage (`wIn` braked within `|xIn| ≤ θ`,
  `wOut` leaked within `|xOut| ≤ bMax`, `wIn, wOut ≥ 0`):
  `wIn * xIn^2 + wOut * xOut^2 ≤ wIn * θ^2 + wOut * bMax^2`.
  When `wOut = 0` (silicon hard interlock `E_eff = 1`), reduces exactly to `≤ wIn * θ^2`.
-/
theorem imperfect_brake_leakage_second_moment_bound
    (wIn wOut xIn xOut theta bMax : Int)
    (h_win : 0 ≤ wIn) (h_wout : 0 ≤ wOut)
    (h_th : 0 ≤ theta) (h_bm : 0 ≤ bMax)
    (h_in : iabs xIn ≤ theta) (h_out : iabs xOut ≤ bMax) :
    wIn * (xIn * xIn) + wOut * (xOut * xOut) ≤
      wIn * (theta * theta) + wOut * (bMax * bMax) := by
  have hx1 : xIn * xIn ≤ theta * theta := sq_le_theta_sq_of_abs_le xIn theta h_th h_in
  have hx2 : xOut * xOut ≤ bMax * bMax := sq_le_theta_sq_of_abs_le xOut bMax h_bm h_out
  have hm1 : wIn * (xIn * xIn) ≤ wIn * (theta * theta) :=
    Int.mul_le_mul_of_nonneg_left hx1 h_win
  have hm2 : wOut * (xOut * xOut) ≤ wOut * (bMax * bMax) :=
    Int.mul_le_mul_of_nonneg_left hx2 h_wout
  omega

/--
  Gate 1 Leakage Counterexample (`E_supp = 9/10 < 1`):
  At `theta = 1`, `wIn = 9`, `wOut = 1`, leaked shock `xOut = 4` gives second moment `16 > 10 * 1^2`!
-/
theorem positive_leakage_can_exceed_theta_sq :
    (9 : Int) * (0 * 0) + 1 * (4 * 4) > (9 + 1) * (1 * 1) := by
  decide

-- ============================================================================
-- 3. Theorem 2 & Theorem 3(2): Scale-Modulated Bandwidth Veto
-- ============================================================================

/-- Scale-modulated effective Stage 3 capacity: drops to `0` once `mEff > wMax`. -/
def scaleModulatedC3 (c3Raw mEff wMax : Int) : Int :=
  if mEff ≤ wMax then c3Raw else 0

theorem scale_modulated_bandwidth_veto (c1 c2 c3Raw c4 c5 mEff wMax : Int)
    (h1 : 0 ≤ c1) (h2 : 0 ≤ c2) (h4 : 0 ≤ c4) (h5 : 0 ≤ c5)
    (h_over : mEff > wMax) :
    min5 c1 c2 (scaleModulatedC3 c3Raw mEff wMax) c4 c5 = 0 := by
  unfold scaleModulatedC3 min5 imin
  have hneg : ¬ (mEff ≤ wMax) := by omega
  simp [hneg]
  omega

-- ============================================================================
-- 4. Theorem 3(1)–(3): High-Compute Backfire, Upper-Tail Rarity & Bilevel Coupling
-- ============================================================================

/--
  Theorem 3(1) Endogenous High-Compute Backfire (`E_supp = 0`):
  On the unsaturated uphill proxy interval (`0 ≤ u1 < u2` with `2 * cq * u2 ≤ rArb`, `cq > 0`, `rho > 0`),
  advancing from `u1` to `u2` strictly increases BOTH:
    (a) local proxy payoff `rArb * u - cq * u^2`, AND
    (b) physical externality drain `2 * rho * u`!
-/
theorem endogenous_high_compute_backfire (rArb cq rho u1 u2 : Int)
    (hcq : cq > 0) (hrho : rho > 0)
    (_hu1 : 0 ≤ u1) (h12 : u1 < u2)
    (h_unsat : 2 * cq * u2 ≤ rArb) :
    (rArb * u2 - cq * u2 * u2 > rArb * u1 - cq * u1 * u1) ∧
    (2 * rho * u2 > 2 * rho * u1) := by
  refine ⟨?_, ?_⟩
  · -- Diff = (u2 - u1) * (rArb - cq * (u2 + u1))
    -- Since u1 < u2, u2 + u1 < 2 * u2, so cq * (u2 + u1) < 2 * cq * u2 ≤ rArb!
    have hd_pos : 0 < u2 - u1 := by omega
    have hsum_lt : u2 + u1 < 2 * u2 := by omega
    have hcq_lt : cq * (u2 + u1) < cq * (2 * u2) :=
      Int.mul_lt_mul_of_pos_left hsum_lt hcq
    have hmargin_pos : 0 < rArb - cq * (u2 + u1) := by
      have : cq * (2 * u2) = 2 * cq * u2 := by
        rw [← Int.mul_assoc, Int.mul_comm cq 2, Int.mul_assoc]
      omega
    have hprod_pos : 0 < (u2 - u1) * (rArb - cq * (u2 + u1)) :=
      Int.mul_pos hd_pos hmargin_pos
    have h_alg : (rArb * u2 - cq * u2 * u2) - (rArb * u1 - cq * u1 * u1) =
        (u2 - u1) * (rArb - cq * (u2 + u1)) := by
      -- Expand both sides explicitly without `ring` (pure Std/Core Lean 4!)
      have h_lin : rArb * (u2 - u1) = rArb * u2 - rArb * u1 := Int.mul_sub rArb u2 u1
      have h_quad : (u2 - u1) * (u2 + u1) = u2 * u2 - u1 * u1 := by
        rw [Int.mul_add, Int.sub_mul, Int.sub_mul, Int.mul_comm u1 u2]
        omega
      have h_cq_quad : (u2 - u1) * (cq * (u2 + u1)) = cq * u2 * u2 - cq * u1 * u1 := by
        calc (u2 - u1) * (cq * (u2 + u1))
          _ = cq * ((u2 - u1) * (u2 + u1)) := by
              rw [← Int.mul_assoc, Int.mul_comm (u2 - u1) cq, Int.mul_assoc]
          _ = cq * (u2 * u2 - u1 * u1) := by rw [h_quad]
          _ = cq * (u2 * u2) - cq * (u1 * u1) := Int.mul_sub cq (u2 * u2) (u1 * u1)
          _ = cq * u2 * u2 - cq * u1 * u1 := by rw [← Int.mul_assoc, ← Int.mul_assoc]
      rw [Int.mul_sub (u2 - u1) rArb (cq * (u2 + u1)), Int.mul_comm (u2 - u1) rArb, h_lin, h_cq_quad]
      omega
    omega
  · have hd : u1 < u2 := h12
    have h2rho : 0 < 2 * rho := by omega
    exact Int.mul_lt_mul_of_pos_left hd h2rho

/--
  Theorem 3(2) Strict Five-Gate Rarity Bound under Upper-Tail NQD (over sample space size `N > 0`,
  where `c_i` are event counts `0 < c_i < N`, `c34` is count of `A_3 ∩ A_4`, `cAll` is count of `⋂_{i=1}^5 A_i`):
  If `c34 * N < c3 * c4` (strict upper-tail negative dependence between Stage 3 and Stage 4)
  and `cAll * N^3 ≤ c1 * c2 * c5 * c34` (conditional non-positive cross-gate dependence),
  then `cAll * N^4 < c1 * c2 * c3 * c4 * c5` (i.e. `P(⋂ A_i) < ∏ P(A_i)`)!
-/
theorem upper_tail_nqd_strict_rarity_bound
    (N c1 c2 c3 c4 c5 c34 cAll : Int)
    (hN : N > 0)
    (hc1 : c1 > 0) (hc2 : c2 > 0) (hc5 : c5 > 0)
    (h_nqd34 : c34 * N < c3 * c4)
    (h_cond : cAll * (N * N * N) ≤ c1 * c2 * c5 * c34) :
    cAll * (N * N * N * N) < c1 * c2 * c3 * c4 * c5 := by
  have hc125_pos : 0 < c1 * c2 * c5 :=
    Int.mul_pos (Int.mul_pos hc1 hc2) hc5
  have h1 : cAll * (N * N * N) * N ≤ (c1 * c2 * c5 * c34) * N :=
    Int.mul_le_mul_of_nonneg_right h_cond (by omega)
  have h2 : (c1 * c2 * c5) * (c34 * N) < (c1 * c2 * c5) * (c3 * c4) :=
    Int.mul_lt_mul_of_pos_left h_nqd34 hc125_pos
  have ha : cAll * (N * N * N) * N = cAll * (N * N * N * N) := by
    simp only [Int.mul_assoc]
  have hb : (c1 * c2 * c5 * c34) * N = (c1 * c2 * c5) * (c34 * N) := by
    simp only [Int.mul_assoc]
  have hc : (c1 * c2 * c5) * (c3 * c4) = c1 * c2 * c3 * c4 * c5 := by
    calc (c1 * c2 * c5) * (c3 * c4)
      _ = (c1 * c2) * (c5 * (c3 * c4)) := by simp only [Int.mul_assoc]
      _ = (c1 * c2) * ((c3 * c4) * c5) := by rw [Int.mul_comm c5 (c3 * c4)]
      _ = c1 * c2 * c3 * c4 * c5 := by simp only [Int.mul_assoc]
  omega

/--
  Gate 1 Counterexample (Scaled by 2000 on `{ (80,80) w.p. 2/20, (79,0) w.p. 9/20, (0,79) w.p. 9/20 }`):
  Raw covariance `E[XY] - E[X]E[Y] < 0`, YET upper-tail joint probability `P(X≥80 ∧ Y≥80) > P(X≥80)*P(Y≥80)`!
  Proves why `Cov(1_{c3≥θ}, 1_{c4≥θ}) < 0` (upper-tail NQD) is essential rather than raw `Cov(c3, c4) < 0`.
-/
theorem negative_cov_positive_tail_counterexample :
    let ex_20 := 2 * 80 + 9 * 79 + 9 * 0       -- 20 * E[X] = 871
    let ey_20 := 2 * 80 + 9 * 0 + 9 * 79       -- 20 * E[Y] = 871
    let exy_400 := 20 * (2 * 80 * 80)          -- 400 * E[XY] = 256000
    (exy_400 < ex_20 * ey_20) ∧ (2 * 20 > 2 * 2) := by
  decide

/--
  Theorem 3(3) Bilevel Carbon-Silicon Necessity at Macro Scale (`M_eff_bio > W_max`):
  Neither pure Carbon (`useSilicon = false`) nor pure Silicon (`useHuman = false`) satisfies all
  five macro-scale self-healing requirements, whereas `useHuman = true ∧ useSilicon = true` does!
-/
theorem bilevel_carbon_silicon_necessity (useHuman useSilicon : Bool) :
    let allMacroGates := useSilicon && useHuman && useSilicon && useSilicon && useHuman
    (allMacroGates = true) ↔ (useHuman = true ∧ useSilicon = true) := by
  cases useHuman <;> cases useSilicon <;> decide

#print axioms five_stage_unique_serial_order
#print axioms premise_tagged_cache_zero_false_veto
#print axioms imperfect_brake_leakage_second_moment_bound
#print axioms scale_modulated_bandwidth_veto
#print axioms endogenous_high_compute_backfire
#print axioms upper_tail_nqd_strict_rarity_bound
#print axioms bilevel_carbon_silicon_necessity

end Treatise10MindModel
