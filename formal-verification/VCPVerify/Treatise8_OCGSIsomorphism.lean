/-
  ==============================================================================
  Treatise #8 (Monograph Root SSOT):
  formal-verification/ —— 基于 Non-IID 第一性原理的推论推演与 OCGS 同构证明.md
  The Generation, Persistence, and Evolution of Open Complex Giant Systems:
  First-Principles Deductions from Non-IID Dynamics & OCGS Isomorphism Proof
  ==============================================================================
  Formalizes the unique mathematical & cybernetic pillars of Treatise #8 on top
  of `VCPCore`, `Law3_CognitiveCancellation`, `Law4_OrthogonalPruning`, and
  `Treatise7_ValueChainPhysics`:
    1. Deduction V (Mechanism — Arrow's Impossibility & Nash Shared-Resource Prisoner's Dilemma):
       - Full deductive proof of Arrow's Impossibility Theorem over all 6^36
         social welfare rules `F : Ord3 → Ord3 → Ord3` for `|X| = 3` schedules:
         Pareto Unanimity + Independence of Irrelevant Alternatives (IIA)
         forces either Agent 1 or Agent 2 to be a dictator!
       - Parameterized 2-Player Shared-Resource Hoarding Prisoner's Dilemma:
         Under `temptGain > 0` and `crashPenalty > temptGain`, `Hoard` strictly
         dominates `Share`, `(Hoard, Hoard)` is the unique pure-strategy Nash
         equilibrium, and `(Share, Share)` strictly Pareto-dominates `(Hoard, Hoard)`.
    2. Deduction VII (Dynamics — Qian Xuesen's Dual-Chief Orthogonal Alignment):
       - Forward co-directional alignment (`vAdmin ≥ 0 ∧ vArch ≥ 0`) guarantees
         `vAdmin * vArch ≥ 0`, zero intra-dimensional cancellation (`ΔW = 0`),
         and lossless net forward progress (`vAdmin + vArch ≥ 0`);
       - Executive overreach opposing physical kitting readiness (`vAdmin > 0 ∧ vArch < 0`)
         strictly generates governance cancellation (`ΔW > 0`).
    3. Part III Bridge Guarantee — Stationary Unmodeled-Residual Refinement (`≤` & `<`):
       - Proves across an arbitrary stationary coupling list `(cid, cost)` (`cost ≥ 0`)
         that refining coverage (`modeledCurr id → modeledNext id`) yields
         `W_min(Π_{k+1} | Ξ_k) ≤ W_min(Π_k | Ξ_k)` (strictly `<` when absorbing a
         positive-cost blind spot, plus a Gate 1 non-stationary shock countermodel).
-/

import VCPVerify.VCPCore
import VCPVerify.Law3_CognitiveCancellation
import VCPVerify.Law4_OrthogonalPruning
import VCPVerify.Treatise7_ValueChainPhysics

namespace Treatise8OCGSIsomorphism

open VCPCore
open Law3CognitiveCancellation
open Law4OrthogonalPruning
open Treatise7ValueChainPhysics

-- ============================================================================
-- 1. Deduction V: Full Proof of Arrow's Impossibility (`|X| = 3`) & Nash Deadlock
-- ============================================================================

/-- Three distinct candidate global schedules `{A, B, C}`. -/
inductive Alt3 where
  | A | B | C
  deriving DecidableEq, Repr

/-- All `3! = 6` strict linear preference orderings over `{A, B, C}`. -/
inductive Ord3 where
  | ABC | ACB | BAC | BCA | CAB | CBA
  deriving DecidableEq, Repr

/-- Strict pairwise preference `x ≻_r y` induced by strict linear order `r : Ord3`. -/
def prefers (r : Ord3) (x y : Alt3) : Bool :=
  match r, x, y with
  | .ABC, .A, .B | .ABC, .A, .C | .ABC, .B, .C => true
  | .ACB, .A, .C | .ACB, .A, .B | .ACB, .C, .B => true
  | .BAC, .B, .A | .BAC, .B, .C | .BAC, .A, .C => true
  | .BCA, .B, .C | .BCA, .B, .A | .BCA, .C, .A => true
  | .CAB, .C, .A | .CAB, .C, .B | .CAB, .A, .B => true
  | .CBA, .C, .B | .CBA, .C, .A | .CBA, .B, .A => true
  | _, _, _ => false

theorem prefers_trans (r : Ord3) (x y z : Alt3) :
    prefers r x y = true → prefers r y z = true → prefers r x z = true := by
  cases r <;> cases x <;> cases y <;> cases z <;> decide

theorem prefers_total_of_ne (r : Ord3) (x y : Alt3) (hxy : x ≠ y) :
    prefers r x y = false → prefers r y x = true := by
  cases r <;> cases x <;> cases y <;> simp_all [prefers]

/-- Pareto Unanimity: whenever both subsystems strictly prefer `x` over `y`, `F` ranks `x ≻ y`. -/
def Pareto2 (F : Ord3 → Ord3 → Ord3) : Prop :=
  ∀ r1 r2 x y, prefers r1 x y = true → prefers r2 x y = true →
    prefers (F r1 r2) x y = true

/-- Independence of Irrelevant Alternatives (IIA): social ranking of `(x, y)` depends only on individual rankings of `(x, y)`. -/
def IIA2 (F : Ord3 → Ord3 → Ord3) : Prop :=
  ∀ r1 r2 s1 s2 x y,
    prefers r1 x y = prefers s1 x y →
    prefers r2 x y = prefers s2 x y →
    prefers (F r1 r2) x y = prefers (F s1 s2) x y

/-- Agent 1 is a dictator if `F` always copies Agent 1's strict preference on every pair `(x, y)`. -/
def IsDictator1 (F : Ord3 → Ord3 → Ord3) : Prop :=
  ∀ r1 r2 x y, prefers r1 x y = true → prefers (F r1 r2) x y = true

/-- Agent 2 is a dictator if `F` always copies Agent 2's strict preference on every pair `(x, y)`. -/
def IsDictator2 (F : Ord3 → Ord3 → Ord3) : Prop :=
  ∀ r1 r2 x y, prefers r2 x y = true → prefers (F r1 r2) x y = true

/-- Helper: given any ordered pair `(u, v)` with `u ≠ v` and a desired Bool `b`, there exists `r : Ord3` with `prefers r u v = b`. -/
private theorem dict1_from_AC (F : Ord3 → Ord3 → Ord3)
    (hP : Pareto2 F) (hI : IIA2 F)
    (h_AC : prefers (F .ABC .BCA) .A .C = true) :
    IsDictator1 F := by
  -- Step 1: Agent 1 forces `A ≻ B` via profile `(ACB, CBA)` (`A ≻ C` by IIA + `C ≻ B` by Pareto)
  have h_AB_w : prefers (F .ACB .CBA) .A .B = true := by
    have h1 : prefers (F .ACB .CBA) .A .C = true := by
      rw [hI .ACB .CBA .ABC .BCA .A .C rfl rfl]; exact h_AC
    have h2 : prefers (F .ACB .CBA) .C .B = true := hP .ACB .CBA .C .B rfl rfl
    exact prefers_trans _ .A .C .B h1 h2
  -- Step 2: Agent 1 forces `C ≻ B` via profile `(CAB, BCA)` (`C ≻ A` by Pareto + `A ≻ B` by IIA)
  have h_CB_w : prefers (F .CAB .BCA) .C .B = true := by
    have h1 : prefers (F .CAB .BCA) .C .A = true := hP .CAB .BCA .C .A rfl rfl
    have h2 : prefers (F .CAB .BCA) .A .B = true := by
      rw [hI .CAB .BCA .ACB .CBA .A .B rfl rfl]; exact h_AB_w
    exact prefers_trans _ .C .A .B h1 h2
  -- Step 3: Agent 1 forces `C > A` via `(CBA, BAC)` (`C > B` from Step 2 + `B > A` by Pareto)
  have h_CA_w : prefers (F .CBA .BAC) .C .A = true := by
    have h1 : prefers (F .CBA .BAC) .C .B = true := by
      rw [hI .CBA .BAC .CAB .BCA .C .B rfl rfl]; exact h_CB_w
    have h2 : prefers (F .CBA .BAC) .B .A = true := hP .CBA .BAC .B .A rfl rfl
    exact prefers_trans _ .C .B .A h1 h2
  -- Step 4: Agent 1 forces `B > A` via `(BCA, ABC)` (`B > C` by Pareto + `C > A` from Step 3)
  have h_BA_w : prefers (F .BCA .ABC) .B .A = true := by
    have h1 : prefers (F .BCA .ABC) .B .C = true := hP .BCA .ABC .B .C rfl rfl
    have h2 : prefers (F .BCA .ABC) .C .A = true := by
      rw [hI .BCA .ABC .CBA .BAC .C .A rfl rfl]; exact h_CA_w
    exact prefers_trans _ .B .C .A h1 h2
  -- Step 5: Agent 1 forces `B > C` via `(BAC, ACB)` (`B > A` from Step 4 + `A > C` by Pareto)
  have h_BC_w : prefers (F .BAC .ACB) .B .C = true := by
    have h1 : prefers (F .BAC .ACB) .B .A = true := by
      rw [hI .BAC .ACB .BCA .ABC .B .A rfl rfl]; exact h_BA_w
    have h2 : prefers (F .BAC .ACB) .A .C = true := hP .BAC .ACB .A .C rfl rfl
    exact prefers_trans _ .B .A .C h1 h2
  intro r1 r2 x y hr1
  cases h2 : prefers r2 x y with
  | true => exact hP r1 r2 x y hr1 h2
  | false =>
    cases x <;> cases y
    · cases r1 <;> cases hr1
    · rw [hI r1 r2 .ACB .CBA .A .B hr1 h2]; exact h_AB_w
    · rw [hI r1 r2 .ABC .BCA .A .C hr1 h2]; exact h_AC
    · rw [hI r1 r2 .BCA .ABC .B .A hr1 h2]; exact h_BA_w
    · cases r1 <;> cases hr1
    · rw [hI r1 r2 .BAC .ACB .B .C hr1 h2]; exact h_BC_w
    · rw [hI r1 r2 .CBA .BAC .C .A hr1 h2]; exact h_CA_w
    · rw [hI r1 r2 .CAB .BCA .C .B hr1 h2]; exact h_CB_w
    · cases r1 <;> cases hr1

/-- Symmetry: when Agent 2 is decisive on `(B, C)`, Agent 2 is a dictator on all pairs. -/
private theorem dict2_via_swap (F : Ord3 → Ord3 → Ord3)
    (hP : Pareto2 F) (hI : IIA2 F)
    (h_BC2 : prefers (F .ACB .BAC) .B .C = true) :
    IsDictator2 F := by
  have h_BA2 : prefers (F .CAB .BCA) .B .A = true := by
    have h1 : prefers (F .CAB .BCA) .B .C = true := by
      rw [hI .CAB .BCA .ACB .BAC .B .C rfl rfl]; exact h_BC2
    have h2 : prefers (F .CAB .BCA) .C .A = true := hP .CAB .BCA .C .A rfl rfl
    exact prefers_trans _ .B .C .A h1 h2
  have h_CA2 : prefers (F .ACB .CBA) .C .A = true := by
    have h1 : prefers (F .ACB .CBA) .C .B = true := hP .ACB .CBA .C .B rfl rfl
    have h2 : prefers (F .ACB .CBA) .B .A = true := by
      rw [hI .ACB .CBA .CAB .BCA .B .A rfl rfl]; exact h_BA2
    exact prefers_trans _ .C .B .A h1 h2
  have h_CB2 : prefers (F .ABC .CAB) .C .B = true := by
    have h1 : prefers (F .ABC .CAB) .C .A = true := by
      rw [hI .ABC .CAB .ACB .CBA .C .A rfl rfl]; exact h_CA2
    have h2 : prefers (F .ABC .CAB) .A .B = true := hP .ABC .CAB .A .B rfl rfl
    exact prefers_trans _ .C .A .B h1 h2
  have h_AB2 : prefers (F .BAC .ACB) .A .B = true := by
    have h1 : prefers (F .BAC .ACB) .A .C = true := hP .BAC .ACB .A .C rfl rfl
    have h2 : prefers (F .BAC .ACB) .C .B = true := by
      rw [hI .BAC .ACB .ABC .CAB .C .B rfl rfl]; exact h_CB2
    exact prefers_trans _ .A .C .B h1 h2
  have h_AC2 : prefers (F .BCA .ABC) .A .C = true := by
    have h1 : prefers (F .BCA .ABC) .A .B = true := by
      rw [hI .BCA .ABC .BAC .ACB .A .B rfl rfl]; exact h_AB2
    have h2 : prefers (F .BCA .ABC) .B .C = true := hP .BCA .ABC .B .C rfl rfl
    exact prefers_trans _ .A .B .C h1 h2
  intro r1 r2 x y hr2
  cases h1 : prefers r1 x y with
  | true => exact hP r1 r2 x y h1 hr2
  | false =>
    cases x <;> cases y
    · cases r2 <;> cases hr2
    · rw [hI r1 r2 .BAC .ACB .A .B h1 hr2]; exact h_AB2
    · rw [hI r1 r2 .BCA .ABC .A .C h1 hr2]; exact h_AC2
    · rw [hI r1 r2 .CAB .BCA .B .A h1 hr2]; exact h_BA2
    · cases r2 <;> cases hr2
    · rw [hI r1 r2 .ACB .BAC .B .C h1 hr2]; exact h_BC2
    · rw [hI r1 r2 .ACB .CBA .C .A h1 hr2]; exact h_CA2
    · rw [hI r1 r2 .ABC .CAB .C .B h1 hr2]; exact h_CB2
    · cases r2 <;> cases hr2

/--
  Deduction V (Mechanism — Exact Arrow Impossibility over ALL `6^36` Social Welfare Rules):
  Every strict-ranking aggregation rule `F : Ord3 → Ord3 → Ord3` satisfying Pareto Unanimity
  and Independence of Irrelevant Alternatives (IIA) is NECESSARILY dictatorial (`IsDictator1 F ∨ IsDictator2 F`).
-/
theorem arrow_impossibility_three_schedules (F : Ord3 → Ord3 → Ord3)
    (hP : Pareto2 F) (hI : IIA2 F) :
    IsDictator1 F ∨ IsDictator2 F := by
  have hBC_pareto : prefers (F .ABC .BCA) .B .C = true := hP .ABC .BCA .B .C rfl rfl
  cases hAB : prefers (F .ABC .BCA) .A .B with
  | true =>
    left
    have hAC : prefers (F .ABC .BCA) .A .C = true :=
      prefers_trans _ .A .B .C hAB hBC_pareto
    exact dict1_from_AC F hP hI hAC
  | false =>
    right
    have hBA : prefers (F .ABC .BCA) .B .A = true :=
      prefers_total_of_ne _ .A .B (by decide) hAB
    have hBA_2 : prefers (F .ACB .BAC) .B .A = true := by
      rw [hI .ACB .BAC .ABC .BCA .B .A rfl rfl]; exact hBA
    have hAC_2 : prefers (F .ACB .BAC) .A .C = true := hP .ACB .BAC .A .C rfl rfl
    have hBC_2 : prefers (F .ACB .BAC) .B .C = true :=
      prefers_trans _ .B .A .C hBA_2 hAC_2
    exact dict2_via_swap F hP hI hBC_2

/--
  Deduction V (Parameterized 2-Player Shared-Resource Hoarding Prisoner's Dilemma):
  Under scarce shared kitting stock where unilateral poaching yields `+temptGain` (`temptGain > 0`)
  and opponent hoarding inflicts `-crashPenalty` (`crashPenalty > temptGain`):
  (i) `Hoard` (`true`) strictly dominates `Share` (`false`) against EVERY opponent strategy;
  (ii) `(Hoard, Hoard)` is the UNIQUE pure-strategy Nash equilibrium across all 4 profiles;
  (iii) `(Share, Share)` strictly Pareto-dominates `(Hoard, Hoard)` for BOTH players (zero scalarization!).
-/
def hoardGamePayoff (myHoard otherHoard : Bool) (shareVal temptGain crashPenalty : Int) : Int :=
  match myHoard, otherHoard with
  | false, false => shareVal
  | true,  false => shareVal + temptGain
  | false, true  => shareVal - crashPenalty
  | true,  true  => shareVal + temptGain - crashPenalty

def isPureNash (a1 a2 : Bool) (shareVal temptGain crashPenalty : Int) : Prop :=
  hoardGamePayoff a1 a2 shareVal temptGain crashPenalty ≥
    hoardGamePayoff (!a1) a2 shareVal temptGain crashPenalty ∧
  hoardGamePayoff a2 a1 shareVal temptGain crashPenalty ≥
    hoardGamePayoff (!a2) a1 shareVal temptGain crashPenalty

theorem nash_shared_resource_prisoners_dilemma
    (shareVal temptGain crashPenalty : Int)
    (h_tempt : temptGain > 0)
    (h_crash : crashPenalty > temptGain) :
    -- (i) Hoard strictly dominates Share against both opponent actions:
    (∀ opp : Bool,
      hoardGamePayoff true opp shareVal temptGain crashPenalty >
      hoardGamePayoff false opp shareVal temptGain crashPenalty) ∧
    -- (ii) (Hoard, Hoard) is the UNIQUE pure-strategy Nash equilibrium:
    (∀ a1 a2 : Bool,
      isPureNash a1 a2 shareVal temptGain crashPenalty ↔ (a1 = true ∧ a2 = true)) ∧
    -- (iii) (Share, Share) strictly Pareto-dominates (Hoard, Hoard) for BOTH agents:
    (hoardGamePayoff false false shareVal temptGain crashPenalty >
      hoardGamePayoff true true shareVal temptGain crashPenalty) := by
  refine ⟨?_, ?_, ?_⟩
  · intro opp
    cases opp <;> simp [hoardGamePayoff] <;> omega
  · intro a1 a2
    cases a1 <;> cases a2 <;> simp [isPureNash, hoardGamePayoff] <;> omega
  · simp [hoardGamePayoff]
    omega

-- ============================================================================
-- 2. Deduction VII: Qian Xuesen's Dual-Chief Orthogonal Alignment
-- ============================================================================

/--
  Deduction VII (Dynamics — Dual-Chief Forward Co-Directional Alignment):
  When Administrative Commander (`vAdmin ≥ 0`) and Chief Architect (`vArch ≥ 0`) act
  co-directionally within homogeneous dimension `m`, cross-line inner product `vAdmin * vArch ≥ 0`,
  explicit governance cancellation `listL1 [vAdmin, vArch] - iabs (listNet [vAdmin, vArch])` is `0`,
  and net forward output `listNet [vAdmin, vArch]` equals `vAdmin + vArch ≥ 0`.
-/
theorem dual_chief_forward_zero_cancellation (vAdmin vArch : Int)
    (ha : vAdmin ≥ 0) (hb : vArch ≥ 0) :
    vAdmin * vArch ≥ 0 ∧
    listL1 [vAdmin, vArch] - iabs (listNet [vAdmin, vArch]) = 0 ∧
    listNet [vAdmin, vArch] = vAdmin + vArch := by
  refine ⟨Int.mul_nonneg ha hb, ?_, ?_⟩
  · simp only [listL1, listNet]
    unfold iabs
    omega
  · simp [listNet]

/--
  Deduction VII Counterfactual (Dual-Chief Overreach Opposition):
  Whenever an administrative expedite mandate opposes physical kitting readiness
  (`vAdmin > 0 ∧ vArch < 0`), `vAdmin * vArch < 0` and governance cancellation is strictly positive!
-/
theorem dual_chief_opposition_strict_cancellation (vAdmin vArch : Int)
    (ha : vAdmin > 0) (hb : vArch < 0) :
    vAdmin * vArch < 0 ∧
    listL1 [vAdmin, vArch] - iabs (listNet [vAdmin, vArch]) > 0 := by
  refine ⟨Int.mul_neg_of_pos_of_neg ha hb, ?_⟩
  exact ocgs_uncoordinated_scarcity_cancellation vAdmin vArch ha hb

-- ============================================================================
-- 3. Part III Bridge Guarantee: Stationary Unmodeled-Residual Refinement (`≤` & `<`)
-- ============================================================================

/-- Aggregate unmodeled residual floor over a stationary list of physical coupling `(id, cost)` pairs. -/
def unmodeledResidualSum (modeled : Nat → Bool) : List (Nat × Int) → Int
  | [] => 0
  | (cid, cost) :: tl =>
    (if modeled cid then 0 else cost) + unmodeledResidualSum modeled tl

/--
  Stationary Refinement Non-Increase Theorem (`W_min(Pi_{k+1} | Xi_k) <= W_min(Pi_k | Xi_k)`):
  Under a FIXED stationary physical coupling set `couplings` (all non-negative costs),
  refining coverage (`∀ id, modeledCurr id = true → modeledNext id = true`) unconditionally
  yields `unmodeledResidualSum modeledNext couplings ≤ unmodeledResidualSum modeledCurr couplings`.
-/
theorem stationary_refinement_nonincreasing_unmodeled_floor
    (modeledCurr modeledNext : Nat → Bool)
    (h_refine : ∀ cid, modeledCurr cid = true → modeledNext cid = true)
    (couplings : List (Nat × Int))
    (h_nonneg : ∀ p ∈ couplings, p.2 ≥ 0) :
    unmodeledResidualSum modeledNext couplings ≤ unmodeledResidualSum modeledCurr couplings := by
  induction couplings with
  | nil =>
    simp [unmodeledResidualSum]
  | cons p tl ih =>
    rcases p with ⟨cid, cost⟩
    have hcost : cost ≥ 0 := h_nonneg (cid, cost) (List.mem_cons_self ..)
    have htl := ih (fun q hq => h_nonneg q (List.mem_cons_of_mem (cid, cost) hq))
    unfold unmodeledResidualSum
    cases hc : modeledCurr cid with
    | true =>
      have hn : modeledNext cid = true := h_refine cid hc
      simp [hn]
      omega
    | false =>
      cases modeledNext cid <;> simp <;> omega

/--
  Strict Blind-Spot Reduction Theorem:
  If in addition `modeledNext` absorbs at least one previously unmodeled coupling `(cid0, cost0)`
  with `cost0 > 0`, the stationary unmodeled residual floor STRICTLY drops (`<`).
-/
theorem stationary_refinement_strict_drop_on_blind_spot
    (modeledCurr modeledNext : Nat → Bool)
    (h_refine : ∀ cid, modeledCurr cid = true → modeledNext cid = true)
    (couplings : List (Nat × Int))
    (h_nonneg : ∀ p ∈ couplings, p.2 ≥ 0)
    (cid0 : Nat) (cost0 : Int)
    (h_mem : (cid0, cost0) ∈ couplings)
    (h_pos : cost0 > 0)
    (h_old_blind : modeledCurr cid0 = false)
    (h_new_mod : modeledNext cid0 = true) :
    unmodeledResidualSum modeledNext couplings < unmodeledResidualSum modeledCurr couplings := by
  induction couplings with
  | nil => cases h_mem
  | cons p tl ih =>
    rcases p with ⟨cid, cost⟩
    have hcost : cost ≥ 0 := h_nonneg (cid, cost) (List.mem_cons_self ..)
    have htl_nonneg : ∀ q ∈ tl, q.2 ≥ 0 := fun q hq => h_nonneg q (List.mem_cons_of_mem (cid, cost) hq)
    unfold unmodeledResidualSum
    rcases List.mem_cons.mp h_mem with h_eq | h_in_tl
    · cases h_eq
      have htl_le := stationary_refinement_nonincreasing_unmodeled_floor modeledCurr modeledNext h_refine tl htl_nonneg
      simp [h_old_blind, h_new_mod]
      omega
    · have htl_lt := ih htl_nonneg h_in_tl
      cases hc : modeledCurr cid with
      | true =>
        have hn : modeledNext cid = true := h_refine cid hc
        simp [hn]
        omega
      | false =>
        cases modeledNext cid <;> simp <;> omega

/--
  Gate 1 Countermodel (Non-Stationary Shock Breaks Unconditional Monotone Drop):
  Under an exogenous structural shock appending a new unmodeled coupling `(99, 50)`,
  even a strict refinement (`modeledNext` covers `1`) has higher unmodeled residual (`50 > 10`)!
-/
theorem nonstationary_shock_refutes_unconditional_drop :
    let mCurr : Nat → Bool := fun id => id == 0
    let mNext : Nat → Bool := fun id => id == 0 || id == 1
    let xiOld : List (Nat × Int) := [(0, 10), (1, 10)]
    let xiNew : List (Nat × Int) := [(0, 10), (1, 10), (99, 50)]
    unmodeledResidualSum mNext xiOld < unmodeledResidualSum mCurr xiOld ∧
    unmodeledResidualSum mNext xiNew > unmodeledResidualSum mCurr xiOld := by
  decide

#print axioms prefers_trans
#print axioms prefers_total_of_ne
#print axioms arrow_impossibility_three_schedules
#print axioms nash_shared_resource_prisoners_dilemma
#print axioms dual_chief_forward_zero_cancellation
#print axioms dual_chief_opposition_strict_cancellation
#print axioms stationary_refinement_nonincreasing_unmodeled_floor
#print axioms stationary_refinement_strict_drop_on_blind_spot
#print axioms nonstationary_shock_refutes_unconditional_drop

end Treatise8OCGSIsomorphism
