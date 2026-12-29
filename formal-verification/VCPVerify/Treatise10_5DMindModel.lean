/-
  ==============================================================================
  Treatise #10 (Monograph Root SSOT):
  ZH: formal-verification/ —— 兼论复杂巨系统总设计师的心智画像与破局机制.md
  EN: formal-verification/ Five-Dimensional Mind Model —— Problem Redefinition and Cognitive Extrapolation in Open Complex Giant Systems.md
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
       - `macro_scale_bilevel_carbon_silicon_closure`: proves via ceiling bandwidth arithmetic that
         when raw coupled scale `M > wMax * q`, biological pruning saturates (`scaleModulatedC3 = 0`,
         `min5 = 0`), whereas silicon orthogonal reduction to `mRed ≤ wMax` restores `min5 > 0`;
       - `discrete_ceiling_collapse_time_weak_inequality`: proves continuous depletion strictly inverts
         (`v0 * d1 < v0 * d2`), while discrete ceiling steps obey `ceil(v0 / d2) ≤ ceil(v0 / d1)`
         with an explicit equality witness `(v0 = 5, d1 = 6, d2 = 8)`.
-/

import VCPVerify.VCPCore
import VCPVerify.Law3_CognitiveCancellation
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
  Theorem 3(3) Macro-Scale Bilevel Carbon-Silicon Closure (Zero Boolean Tautology):
  When raw coupled state dimension `M > wMax * q` (`q > 0, wMax ≥ 1`), unaided biological
  working memory saturates `ceil(M / q) > wMax`, forcing `scaleModulatedC3 = 0` and collapsing
  overall redefinition capability `min5 = 0`. Once silicon orthogonal compression reduces
  exposed active residuals to `mRed ≤ wMax`, positive 5-gate capacity (`min5 > 0`) is restored!
-/
theorem macro_scale_bilevel_carbon_silicon_closure
    (c1 c2 c3Raw c4 c5 M q wMax mRed : Int)
    (h1 : c1 > 0) (h2 : c2 > 0) (h3 : c3Raw > 0) (h4 : c4 > 0) (h5 : c5 > 0)
    (hq : q > 0) (_hw : wMax ≥ 1)
    (h_macro : M > wMax * q)
    (h_silicon_red : mRed ≤ wMax) :
    min5 c1 c2 (scaleModulatedC3 c3Raw ((M + q - 1) / q) wMax) c4 c5 = 0 ∧
    min5 c1 c2 (scaleModulatedC3 c3Raw mRed wMax) c4 c5 > 0 := by
  let n := M + q - 1
  let k := n / q
  let r := n % q
  have hq_ne : q ≠ 0 := by omega
  have hdiv : q * k + r = n := Int.mul_ediv_add_emod n q
  have hr1 : r < q := Int.emod_lt_of_pos n hq
  have hcomm : q * wMax = wMax * q := Int.mul_comm q wMax
  have hk_gt : k > wMax := by
    by_cases hle : k ≤ wMax
    · have hmul : q * k ≤ q * wMax := Int.mul_le_mul_of_nonneg_left hle (by omega)
      dsimp [n] at hdiv
      omega
    · omega
  refine ⟨?_, ?_⟩
  · exact scale_modulated_bandwidth_veto c1 c2 c3Raw c4 c5 k wMax (by omega) (by omega) (by omega) (by omega) hk_gt
  · unfold scaleModulatedC3 min5 imin
    simp [h_silicon_red]
    omega

/--
  Theorem 3(1) Discrete Ceiling Collapse Time Weak Inequality (`≤`) vs Strict Continuous Depletion (`<`):
  For `v0 > 0` and `0 < d1 < d2`, continuous exhaustion time strictly drops (`v0 / d2 < v0 / d1`,
  i.e., `v0 * d1 < v0 * d2`), while discrete ceiling steps `ceil(v0 / d) = (v0 + d - 1) / d` obey
  the weak inequality `ceil(v0 / d2) ≤ ceil(v0 / d1)`, AND equality can occur (`v0=5, d1=6, d2=8`)!
-/
theorem discrete_ceiling_collapse_time_weak_inequality
    (v0 d1 d2 : Int)
    (hv0 : v0 > 0) (hd1 : d1 > 0) (h12 : d1 < d2) :
    v0 * d1 < v0 * d2 ∧
    (v0 + d2 - 1) / d2 ≤ (v0 + d1 - 1) / d1 := by
  refine ⟨Int.mul_lt_mul_of_pos_left h12 hv0, ?_⟩
  let n1 := v0 + d1 - 1
  let k1 := n1 / d1
  let r1 := n1 % d1
  let n2 := v0 + d2 - 1
  let k2 := n2 / d2
  let r2 := n2 % d2
  have hd1_ne : d1 ≠ 0 := by omega
  have hd2_ne : d2 ≠ 0 := by omega
  have hdiv1 : d1 * k1 + r1 = n1 := Int.mul_ediv_add_emod n1 d1
  have hr1_lt : r1 < d1 := Int.emod_lt_of_pos n1 hd1
  have hdiv2 : d2 * k2 + r2 = n2 := Int.mul_ediv_add_emod n2 d2
  have hr2_nn : 0 ≤ r2 := Int.emod_nonneg n2 hd2_ne
  have hd1k1_ge_v0 : d1 * k1 ≥ v0 := by dsimp [n1] at hdiv1; omega
  have hk1_nonneg : 0 ≤ k1 := by
    by_cases hneg : k1 < 0
    · have hle : k1 ≤ -1 := by omega
      have hmul : d1 * k1 ≤ d1 * (-1) := Int.mul_le_mul_of_nonneg_left hle (by omega)
      omega
    · omega
  have hd2k1_ge : d1 * k1 ≤ d2 * k1 := Int.mul_le_mul_of_nonneg_right (by omega) hk1_nonneg
  change k2 ≤ k1
  by_cases hgt : k2 > k1
  · have hk2_ge : k1 + 1 ≤ k2 := by omega
    have hmul2 : d2 * (k1 + 1) ≤ d2 * k2 := Int.mul_le_mul_of_nonneg_left hk2_ge (by omega)
    have hexp : d2 * (k1 + 1) = d2 * k1 + d2 := by rw [Int.mul_add, Int.mul_one]
    dsimp [n2] at hdiv2
    omega
  · omega

theorem discrete_ceiling_equality_witness :
    let v0 : Int := 5; let d1 : Int := 6; let d2 : Int := 8
    d1 < d2 ∧ (v0 + d2 - 1) / d2 = (v0 + d1 - 1) / d1 := by
  decide

-- ============================================================================
-- 5. Cold-Structure & Warm-Placement Organizational Transition Theorem
-- ============================================================================

/--
  Paired node representation `(s_i, rho_i) : Int × Int` across an arbitrary finite organization,
  where `s_i` is intrinsic structural alignment and `rho_i` is off-system counter-resistance.
  Pairing `(s_i, rho_i)` per node eliminates unequal-length list truncation at the type level.
-/
def nodeActions (nodes : List (Int × Int)) : List Int :=
  nodes.map (fun p => p.1 - p.2)

def nodeIntrinsic (nodes : List (Int × Int)) : List Int :=
  nodes.map Prod.fst

theorem listNet_nonneg_of_all_nonneg :
    (vs : List Int) → (∀ v ∈ vs, v ≥ 0) → Law3CognitiveCancellation.listNet vs ≥ 0
  | [], _ => by simp [Law3CognitiveCancellation.listNet]
  | v :: tl, h => by
    have hv : v ≥ 0 := h v (List.mem_cons_self ..)
    have htl : Law3CognitiveCancellation.listNet tl ≥ 0 :=
      listNet_nonneg_of_all_nonneg tl (fun u hu => h u (List.mem_cons_of_mem v hu))
    unfold Law3CognitiveCancellation.listNet
    omega

theorem all_nodeActions_nonneg_iff :
    (nodes : List (Int × Int)) →
    ((∀ v ∈ nodeActions nodes, v ≥ 0) ↔ (∀ p ∈ nodes, p.1 ≥ p.2))
  | [] => by simp [nodeActions]
  | (s, r) :: tl => by
    unfold nodeActions
    simp only [List.map]
    have ih := all_nodeActions_nonneg_iff tl
    constructor
    · intro h p hp
      rcases List.mem_cons.mp hp with rfl | h_tl
      · have h_head : s - r ≥ 0 := h (s - r) (List.mem_cons_self ..)
        omega
      · exact (ih.mp (fun v hv => h v (List.mem_cons_of_mem (s - r) hv))) p h_tl
    · intro h v hv
      rcases List.mem_cons.mp hv with rfl | h_tl
      · have h_head : s ≥ r := h (s, r) (List.mem_cons_self ..)
        omega
      · exact (ih.mpr (fun p hp => h p (List.mem_cons_of_mem (s, r) hp))) v h_tl

/--
  Exact Transition Zero-Cancellation IFF:
  Under non-negative net organizational output (`listNet (nodeActions nodes) ≥ 0`),
  cross-node explicit cancellation vanishes (`Delta W_m = 0`) IF AND ONLY IF
  every node satisfies `s_i ≥ rho_i`.
-/
theorem transition_zero_cancellation_iff
    (nodes : List (Int × Int))
    (h_net : Law3CognitiveCancellation.listNet (nodeActions nodes) ≥ 0) :
    Law3CognitiveCancellation.listL1 (nodeActions nodes) -
      Law3CognitiveCancellation.iabs (Law3CognitiveCancellation.listNet (nodeActions nodes)) = 0 ↔
    (∀ p ∈ nodes, p.1 ≥ p.2) := by
  rw [Law3CognitiveCancellation.list_zero_cancellation_iff_all_nonneg (nodeActions nodes) h_net]
  exact all_nodeActions_nonneg_iff nodes

theorem listNet_nodeActions_le_intrinsic :
    (nodes : List (Int × Int)) →
    (∀ p ∈ nodes, p.2 ≥ 0) →
    Law3CognitiveCancellation.listNet (nodeActions nodes) ≤
      Law3CognitiveCancellation.listNet (nodeIntrinsic nodes)
  | [], _ => by simp [nodeActions, nodeIntrinsic, Law3CognitiveCancellation.listNet]
  | (s, r) :: tl, h_rho => by
    unfold nodeActions nodeIntrinsic
    simp only [List.map]
    unfold Law3CognitiveCancellation.listNet
    have hr : r ≥ 0 := h_rho (s, r) (List.mem_cons_self ..)
    have htl := listNet_nodeActions_le_intrinsic tl
      (fun p hp => h_rho p (List.mem_cons_of_mem (s, r) hp))
    unfold nodeActions nodeIntrinsic at htl
    omega

/--
  Exact Zero Intra-Node Recoil Loss IFF:
  Under non-negative recoil (`∀ p ∈ nodes, p.2 ≥ 0`), realized effective work equals full
  intrinsic structural output (`sum_i v_i = sum_i s_i`) IF AND ONLY IF `∀ p ∈ nodes, p.2 = 0`.
-/
theorem zero_recoil_loss_iff :
    (nodes : List (Int × Int)) →
    (∀ p ∈ nodes, p.2 ≥ 0) →
    (Law3CognitiveCancellation.listNet (nodeActions nodes) =
      Law3CognitiveCancellation.listNet (nodeIntrinsic nodes) ↔
     (∀ p ∈ nodes, p.2 = 0))
  | [], _ => by simp [nodeActions, nodeIntrinsic, Law3CognitiveCancellation.listNet]
  | (s, r) :: tl, h_rho => by
    have hr : r ≥ 0 := h_rho (s, r) (List.mem_cons_self ..)
    have h_tl_rho : ∀ p ∈ tl, p.2 ≥ 0 :=
      fun p hp => h_rho p (List.mem_cons_of_mem (s, r) hp)
    have h_le := listNet_nodeActions_le_intrinsic tl h_tl_rho
    have ih := zero_recoil_loss_iff tl h_tl_rho
    unfold nodeActions nodeIntrinsic at *
    simp only [List.map]
    unfold Law3CognitiveCancellation.listNet
    constructor
    · intro h_eq p hp
      have hr0 : r = 0 := by omega
      have htl_eq : Law3CognitiveCancellation.listNet (List.map (fun p => p.1 - p.2) tl) =
          Law3CognitiveCancellation.listNet (List.map Prod.fst tl) := by omega
      rcases List.mem_cons.mp hp with rfl | h_in_tl
      · exact hr0
      · exact (ih.mp htl_eq) p h_in_tl
    · intro h_all_zero
      have hr0 : r = 0 := h_all_zero (s, r) (List.mem_cons_self ..)
      have htl_eq : Law3CognitiveCancellation.listNet (List.map (fun p => p.1 - p.2) tl) =
          Law3CognitiveCancellation.listNet (List.map Prod.fst tl) :=
        ih.mpr (fun p hp => h_all_zero p (List.mem_cons_of_mem (s, r) hp))
      omega

/--
  Section 5.1(4) Cold-Structure (`∀ p ∈ nodes, p.1 ≥ 0`) ∧ Warm-Placement (`∀ p ∈ nodes, p.2 = 0`):
  Unconditionally guarantees non-negative net work (`listNet vs ≥ 0`), zero cross-node explicit
  cancellation (`Delta W_m = 0`), AND zero intra-node recoil loss (`W_eff = sum_i s_i`).
-/
theorem cold_structure_warm_placement_zero_cancellation
    (nodes : List (Int × Int))
    (h_cold : ∀ p ∈ nodes, p.1 ≥ 0)
    (h_warm : ∀ p ∈ nodes, p.2 = 0) :
    let vs := nodeActions nodes
    Law3CognitiveCancellation.listNet vs ≥ 0 ∧
    Law3CognitiveCancellation.listL1 vs - Law3CognitiveCancellation.iabs (Law3CognitiveCancellation.listNet vs) = 0 ∧
    Law3CognitiveCancellation.listNet vs = Law3CognitiveCancellation.listNet (nodeIntrinsic nodes) := by
  intro vs
  have h_ge : ∀ p ∈ nodes, p.1 ≥ p.2 := by
    intro p hp
    have hs := h_cold p hp
    have hr := h_warm p hp
    omega
  have h_all_nonneg : ∀ v ∈ vs, v ≥ 0 := (all_nodeActions_nonneg_iff nodes).mpr h_ge
  have h_net : Law3CognitiveCancellation.listNet vs ≥ 0 := listNet_nonneg_of_all_nonneg vs h_all_nonneg
  have h_dw : Law3CognitiveCancellation.listL1 vs - Law3CognitiveCancellation.iabs (Law3CognitiveCancellation.listNet vs) = 0 :=
    (transition_zero_cancellation_iff nodes h_net).mpr h_ge
  have h_rho_nonneg : ∀ p ∈ nodes, p.2 ≥ 0 := by
    intro p hp; have hr := h_warm p hp; omega
  have h_recoil : Law3CognitiveCancellation.listNet vs = Law3CognitiveCancellation.listNet (nodeIntrinsic nodes) :=
    (zero_recoil_loss_iff nodes h_rho_nonneg).mpr h_warm
  exact ⟨h_net, h_dw, h_recoil⟩

/--
  Exact Bidirectional Characterization of Simultaneous Zero Cancellation and Zero Recoil Loss:
  Under `∀ p ∈ nodes, p.2 ≥ 0` and forward net output `listNet (nodeActions nodes) ≥ 0`,
  `Delta W_m = 0 ∧ sum_i v_i = sum_i s_i` holds IF AND ONLY IF
  Cold Structure (`∀ p ∈ nodes, p.1 ≥ 0`) AND Warm Placement (`∀ p ∈ nodes, p.2 = 0`) both hold.
-/
theorem cold_structure_warm_placement_full_closure_iff
    (nodes : List (Int × Int))
    (h_rho_nonneg : ∀ p ∈ nodes, p.2 ≥ 0)
    (h_net : Law3CognitiveCancellation.listNet (nodeActions nodes) ≥ 0) :
    (Law3CognitiveCancellation.listL1 (nodeActions nodes) -
       Law3CognitiveCancellation.iabs (Law3CognitiveCancellation.listNet (nodeActions nodes)) = 0 ∧
     Law3CognitiveCancellation.listNet (nodeActions nodes) =
       Law3CognitiveCancellation.listNet (nodeIntrinsic nodes)) ↔
    ((∀ p ∈ nodes, p.1 ≥ 0) ∧ (∀ p ∈ nodes, p.2 = 0)) := by
  constructor
  · rintro ⟨h_dw, h_rec⟩
    have h_ge : ∀ p ∈ nodes, p.1 ≥ p.2 := (transition_zero_cancellation_iff nodes h_net).mp h_dw
    have h_warm : ∀ p ∈ nodes, p.2 = 0 := (zero_recoil_loss_iff nodes h_rho_nonneg).mp h_rec
    have h_cold : ∀ p ∈ nodes, p.1 ≥ 0 := by
      intro p hp
      have h1 := h_ge p hp
      have h2 := h_warm p hp
      omega
    exact ⟨h_cold, h_warm⟩
  · rintro ⟨h_cold, h_warm⟩
    rcases cold_structure_warm_placement_zero_cancellation nodes h_cold h_warm with ⟨_, h_dw, h_rec⟩
    exact ⟨h_dw, h_rec⟩

/--
  Gate 1 Premise-Independence Countermodels & Witness (`by decide`):
  1. Warm-without-Cold (`[(-2, 0), (5, 0)]`): override backdoor `s_1 = -2 < 0` yields `Delta W = 4 > 0`;
  2. Cold-without-Warm severe sabotage (`[(2, 4), (5, 0)]`): recoil `rho_1 = 4 > s_1` yields `Delta W = 4 > 0`;
  3. Cold-without-Warm sub-threshold drag (`[(5, 2), (4, 0)]`): `Delta W = 0`, yet recoil drains output `7 < 9`;
  4. Cold-and-Warm (`[(2, 0), (5, 0)]`): `Delta W = 0` AND full output `7 = 7`.
-/
theorem cold_warm_independence_countermodels_and_witness :
    let nWarmOnly := [((-2 : Int), (0 : Int)), (5, 0)]
    let nColdSabotage := [((2 : Int), (4 : Int)), (5, 0)]
    let nColdDrag := [((5 : Int), (2 : Int)), (4, 0)]
    let nColdWarm := [((2 : Int), (0 : Int)), (5, 0)]
    (Law3CognitiveCancellation.listNet (nodeActions nWarmOnly) > 0 ∧
      Law3CognitiveCancellation.listL1 (nodeActions nWarmOnly) -
        Law3CognitiveCancellation.iabs (Law3CognitiveCancellation.listNet (nodeActions nWarmOnly)) = 4) ∧
    (Law3CognitiveCancellation.listNet (nodeActions nColdSabotage) > 0 ∧
      Law3CognitiveCancellation.listL1 (nodeActions nColdSabotage) -
        Law3CognitiveCancellation.iabs (Law3CognitiveCancellation.listNet (nodeActions nColdSabotage)) = 4) ∧
    (Law3CognitiveCancellation.listL1 (nodeActions nColdDrag) -
        Law3CognitiveCancellation.iabs (Law3CognitiveCancellation.listNet (nodeActions nColdDrag)) = 0 ∧
      Law3CognitiveCancellation.listNet (nodeActions nColdDrag) <
        Law3CognitiveCancellation.listNet (nodeIntrinsic nColdDrag)) ∧
    (Law3CognitiveCancellation.listL1 (nodeActions nColdWarm) -
        Law3CognitiveCancellation.iabs (Law3CognitiveCancellation.listNet (nodeActions nColdWarm)) = 0 ∧
      Law3CognitiveCancellation.listNet (nodeActions nColdWarm) =
        Law3CognitiveCancellation.listNet (nodeIntrinsic nColdWarm)) := by
  decide

#print axioms five_stage_unique_serial_order
#print axioms missing_brake_before_cache_allows_swap
#print axioms premise_tagged_cache_zero_false_veto
#print axioms imperfect_brake_leakage_second_moment_bound
#print axioms positive_leakage_can_exceed_theta_sq
#print axioms scale_modulated_bandwidth_veto
#print axioms endogenous_high_compute_backfire
#print axioms upper_tail_nqd_strict_rarity_bound
#print axioms negative_cov_positive_tail_counterexample
#print axioms macro_scale_bilevel_carbon_silicon_closure
#print axioms discrete_ceiling_collapse_time_weak_inequality
#print axioms discrete_ceiling_equality_witness
#print axioms listNet_nonneg_of_all_nonneg
#print axioms all_nodeActions_nonneg_iff
#print axioms transition_zero_cancellation_iff
#print axioms listNet_nodeActions_le_intrinsic
#print axioms zero_recoil_loss_iff
#print axioms cold_structure_warm_placement_zero_cancellation
#print axioms cold_structure_warm_placement_full_closure_iff
#print axioms cold_warm_independence_countermodels_and_witness

end Treatise10MindModel
