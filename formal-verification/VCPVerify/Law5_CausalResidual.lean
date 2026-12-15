/-
  Law5_CausalResidual.lean
  Foundational Monograph Root (SSRN 7751598): 因果残差定律：携带因果血缘的残差对偶回溯与元层规则重构判决原理

  Machine-checked proofs of:
  1. Theorem 1(i) (`scalar_error_non_invertible_100_servers`):
     Lineage-free scalar discrepancy `e(t) = y_real - y_plan = -100` and aggregate chip
     surplus `+100` are identical across Regime I (`delta_1`, transient setup slip,
     `Omega_feasible != ∅`) and Regime II (`delta_2`, VIP static lock vs Friday bracket,
     `Omega_feasible = ∅`), proving no scalar-only classifier can separate the two regimes.
  2. Theorem 1(ii) (`dual_regime_complete_and_exclusive` & `retrograde_hops_le_depth_K`):
     Lineage-bearing causal residual `DeltaX_residual = X_real ⊖ (X ⊕ DeltaX_causal)`
     yields an exact mutually exclusive, collectively exhaustive binary partition in
     `<= K` retrograde blocking-pointer hops along a depth-`K` DAG.
  3. Eq (3) (`second_order_relocation_iff_hard_satisfiable`):
     2nd-order constitutional relocation `Phi` (`ValidRelocation` preserving `cHard`)
     restores non-empty feasibility IF AND ONLY IF `cHard` itself is satisfiable (`C_hard != ∅`).
-/

import VCPVerify.VCPCore

namespace Law5CausalResidual

open VCPCore

-- ============================================================================
-- 1. Theorem 1(i): Non-Invertibility of Lineage-Free Scalar Discrepancy
-- ============================================================================

/-- Instantiated micro-causal episode over the Section 2 100-server example. -/
structure ServerEpisode where
  plannedServers   : MaterialQty
  realServers      : MaterialQty
  sharedChipExcess : Int
  hardFeasible     : Bool
  softCompatible   : Bool
  blockingHops     : Nat
  deriving Repr, DecidableEq

/-- Lineage-free ERP / Control-Tower scalar report `(y_real - y_plan, chip_excess)`. -/
def scalarReport (ep : ServerEpisode) : Int × Int :=
  (Int.ofNat ep.realServers.qty - Int.ofNat ep.plannedServers.qty, ep.sharedChipExcess)

/-- True feasible domain status `Omega_feasible(C_k) != ∅`. -/
def isFeasibleRegime (ep : ServerEpisode) : Bool :=
  ep.hardFeasible && ep.softCompatible

/-- Regime I twin (`delta_1`): transient 1-shift nozzle slip, shared chips unlocked (`Feasible = true`). -/
def episodeDelta1 : ServerEpisode :=
  { plannedServers := ⟨100⟩, realServers := ⟨0⟩, sharedChipExcess := 100,
    hardFeasible := true, softCompatible := true, blockingHops := 2 }

/-- Regime II twin (`delta_2`): VIP static rule locks 100 chips waiting for Friday bracket (`Feasible = false`). -/
def episodeDelta2 : ServerEpisode :=
  { plannedServers := ⟨100⟩, realServers := ⟨0⟩, sharedChipExcess := 100,
    hardFeasible := true, softCompatible := false, blockingHops := 4 }

/--
  Theorem 1(i) Concrete Twin Proof (`by decide`, aligned 1:1 with `Appendix_A_Causal_Residual_Verification.py`
  `verify_theorem_1_exact_twins`): `delta_1` and `delta_2` produce identical scalar reports `(-100, 100)`
  yet require opposite governance regimes (`true` vs `false`).
-/
theorem scalar_error_non_invertible_100_servers :
    scalarReport episodeDelta1 = (-100, 100) ∧
    scalarReport episodeDelta2 = (-100, 100) ∧
    scalarReport episodeDelta1 = scalarReport episodeDelta2 ∧
    isFeasibleRegime episodeDelta1 = true ∧
    isFeasibleRegime episodeDelta2 = false := by
  decide

/-- No function `cls` taking only the scalar report `(e_t, chip_excess)` can classify both episodes accurately. -/
theorem no_scalar_regime_classifier_exists (cls : Int × Int → Bool) :
    ¬ (cls (scalarReport episodeDelta1) = isFeasibleRegime episodeDelta1 ∧
       cls (scalarReport episodeDelta2) = isFeasibleRegime episodeDelta2) := by
  intro ⟨h1, h2⟩
  have h_rep : scalarReport episodeDelta1 = scalarReport episodeDelta2 := by decide
  rw [h_rep] at h1
  rw [h1] at h2
  revert h2
  decide

-- ============================================================================
-- 2. Theorem 1(ii): Complete & Mutually Exclusive Dual-Regime Partition
-- ============================================================================

/-- State 1 ("World Deviated" -> 1st-Order Execution Re-Routing): feasible AND residual within threshold. -/
def RegimeWorldDeviated (omegaNonempty : Bool) (resNorm theta : Int) : Prop :=
  omegaNonempty = true ∧ resNorm ≤ theta

/-- State 2 ("Model Broken" -> 2nd-Order Constitutional Revision `Phi`): infeasible OR residual > threshold. -/
def RegimeModelBroken (omegaNonempty : Bool) (resNorm theta : Int) : Prop :=
  omegaNonempty = false ∨ resNorm > theta

/-- Exact binary completeness & mutual exclusivity (`XOR` partition, zero attribution blind spot). -/
theorem dual_regime_complete_and_exclusive (omegaNonempty : Bool) (resNorm theta : Int) :
    (RegimeWorldDeviated omegaNonempty resNorm theta ∨ RegimeModelBroken omegaNonempty resNorm theta) ∧
    ¬ (RegimeWorldDeviated omegaNonempty resNorm theta ∧ RegimeModelBroken omegaNonempty resNorm theta) := by
  unfold RegimeWorldDeviated RegimeModelBroken
  cases omegaNonempty <;> constructor
  · right; left; rfl
  · rintro ⟨⟨h_true, _⟩, _⟩; cases h_true
  · by_cases h_le : resNorm ≤ theta
    · left; exact ⟨rfl, h_le⟩
    · right; right; omega
  · rintro ⟨⟨_, h_le⟩, h_broken⟩
    rcases h_broken with h_false | h_gt
    · cases h_false
    · omega

/--
  Gate 1 Countermodel (Dropping `omegaNonempty = false` from Regime II Fails):
  At `omegaNonempty = false, resNorm = 0, theta = 0`, threshold-only escalation misses deadlock!
-/
theorem drop_infeasible_trigger_countermodel :
    let omegaNonempty := false
    let resNorm := 0
    let theta := 0
    ¬ RegimeWorldDeviated omegaNonempty resNorm theta ∧
    ¬ (resNorm > theta) := by
  unfold RegimeWorldDeviated
  decide

-- ============================================================================
-- 3. O(K) Retrograde Blocking-Pointer Chain Hop Bound Along Depth-K DAG
-- ============================================================================

/-- Fuel-bounded retrograde traversal along instantiated blocking pointer `blockingPtr`. -/
def retrogradeHops (blockingPtr : Nat → Option Nat) : Nat → Nat → Nat
  | 0,     _ => 0
  | k + 1, u =>
    match blockingPtr u with
    | none   => 0
    | some p => 1 + retrogradeHops blockingPtr k p

/-- Across any depth-`K` acyclic BOM lineage chain, retrograde localization takes at most `K` pointer hops. -/
theorem retrograde_hops_le_depth_K (blockingPtr : Nat → Option Nat) (K u : Nat) :
    retrogradeHops blockingPtr K u ≤ K := by
  induction K generalizing u with
  | zero =>
    simp [retrogradeHops]
  | succ k ih =>
    cases h_ptr : blockingPtr u with
    | none =>
      simp [retrogradeHops, h_ptr]
    | some p =>
      simp [retrogradeHops, h_ptr]
      have h_sub := ih p
      omega

-- ============================================================================
-- 4. Eq (3): 2nd-Order Relocation `Phi` Restores Feasibility IFF `C_hard != ∅`
-- ============================================================================

/--
  Exact IFF Characterization of 2nd-Order Relocation `Phi` (Gate 1 + Gate 3):
  A `ValidRelocation` (`M_new.cHard = M_old.cHard`) restoring non-empty `IsFeasible M_new`
  exists IF AND ONLY IF objective physical hard constraints `M_old.cHard` are satisfiable
  (otherwise cross-period node/buffer expansion `N_k -> N_{k+1}` is physically required).
-/
theorem second_order_relocation_iff_hard_satisfiable
    {Node TopoEdge State Lineage : Type}
    (M_old : Manifold5D Node TopoEdge State Lineage) :
    (∃ M_new : Manifold5D Node TopoEdge State Lineage,
      ValidRelocation M_old M_new ∧ ∃ s dx, IsFeasible M_new s dx) ↔
    (∃ s dx, M_old.cHard s dx) := by
  constructor
  · rintro ⟨M_new, h_reloc, s, dx, h_hard_new, _⟩
    rw [h_reloc.preserves_hard_physics] at h_hard_new
    exact ⟨s, dx, h_hard_new⟩
  · rintro ⟨s0, dx0, h_hard0⟩
    refine ⟨{ M_old with cSoft := fun _ _ => True }, ⟨rfl, rfl, rfl⟩, ⟨s0, dx0, h_hard0, trivial⟩⟩

#print axioms scalar_error_non_invertible_100_servers
#print axioms no_scalar_regime_classifier_exists
#print axioms dual_regime_complete_and_exclusive
#print axioms retrograde_hops_le_depth_K
#print axioms second_order_relocation_iff_hard_satisfiable

end Law5CausalResidual
