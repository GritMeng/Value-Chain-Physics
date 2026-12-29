/-
  Law5_CausalResidual.lean
  Foundational Monograph SSOT: formal-verification/

  Machine-checked proofs of:
  1. Theorem 1(i) (`scalar_error_non_invertible_100_servers`):
     Lineage-free scalar discrepancy `e(t) = y_real - y_plan = -100` and aggregate chip
     surplus `+100` are identical across Regime I (`delta_1`, transient setup slip,
     `Omega_feasible != ∅`) and Regime II (`delta_2`, VIP static lock vs Friday bracket,
     `Omega_feasible = ∅`), proving no scalar-only classifier can separate the two regimes.
  2. Theorem 1(ii) (`dual_regime_complete_and_exclusive`, `acyclic_dag_terminates_within_rank`,
     & `cyclic_pointer_never_terminates`):
     Lineage-bearing causal residual `DeltaX_residual = X_real ⊖ (X ⊕ DeltaX_causal)`
     yields an exact mutually exclusive, collectively exhaustive binary partition; on any
     strictly rank-decreasing DAG (`rank p < rank u`), retrograde pointer chasing provably
     terminates at a causal root (`blockingPtr root = none`) in `<= rank u` hops (independent
     of fuel), whereas a cyclic pointer graph never terminates (Gate 1 countermodel).
  3. Eq (3) (`second_order_relocation_iff_target_compatible` & `hard_infeasible_blocks_all_relocations`):
     2nd-order meta-level rule reconfiguration `Phi` (`ValidRelocation` preserving `cHard`)
     installs a target policy `targetSoft` and restores feasibility IF AND ONLY IF `cHard ∩ targetSoft != ∅`;
     if `cHard = ∅`, NO `ValidRelocation` can restore feasibility (requiring `ExpandedRelocation`).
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

/-- Lineage-free summary / control-tower scalar report `(y_real - y_plan, chip_excess)`. -/
def scalarReport (ep : ServerEpisode) : Int × Int :=
  (Int.ofNat ep.realServers.qty - Int.ofNat ep.plannedServers.qty, ep.sharedChipExcess)

/-- True feasible domain status `Omega_feasible(C_k) != ∅`. -/
def isFeasibleRegime (ep : ServerEpisode) : Bool :=
  ep.hardFeasible && ep.softCompatible

/-- Regime I twin (`delta_1`): transient 1-shift nozzle slip, shared chips unlocked (`Feasible = true`, `3` hops). -/
def episodeDelta1 : ServerEpisode :=
  { plannedServers := ⟨100⟩, realServers := ⟨0⟩, sharedChipExcess := 100,
    hardFeasible := true, softCompatible := true, blockingHops := 3 }

/-- Regime II twin (`delta_2`): VIP static rule locks 100 chips waiting for Friday bracket (`Feasible = false`, `7` hops). -/
def episodeDelta2 : ServerEpisode :=
  { plannedServers := ⟨100⟩, realServers := ⟨0⟩, sharedChipExcess := 100,
    hardFeasible := true, softCompatible := false, blockingHops := 7 }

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

/-- State 2 ("Model Broken" -> 2nd-Order Meta-Level Rule Reconfiguration `Phi`): infeasible OR residual > threshold. -/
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
-- 3. O(K) Well-Founded Rank-Decreasing DAG Traversal & Cyclic Countermodel
-- ============================================================================

/-- Retrograde traversal returning `(hopsTaken, terminalNode)` given step budget `k`. -/
def retrogradeTrace (blockingPtr : Nat → Option Nat) : Nat → Nat → Nat × Nat
  | 0,     u => (0, u)
  | k + 1, u =>
    match blockingPtr u with
    | none   => (0, u)
    | some p =>
      let res := retrogradeTrace blockingPtr k p
      (1 + res.1, res.2)

/--
  Genuine Well-Founded Acyclic DAG Termination & O(K) Bound:
  Whenever `blockingPtr` strictly decreases topological `rank` (`∀ u p, blockingPtr u = some p → rank p < rank u`),
  for ANY budget `k ≥ rank u`, `retrogradeTrace` genuinely terminates at a causal root
  (`blockingPtr terminalNode = none`) in at most `rank u` hops — NOT merely by exhausting fuel!
-/
theorem acyclic_dag_terminates_within_rank
    (blockingPtr : Nat → Option Nat) (rank : Nat → Nat)
    (h_dag : ∀ u p, blockingPtr u = some p → rank p < rank u) :
    ∀ (k u : Nat), rank u ≤ k →
      (retrogradeTrace blockingPtr k u).1 ≤ rank u ∧
      blockingPtr (retrogradeTrace blockingPtr k u).2 = none := by
  intro k
  induction k with
  | zero =>
    intro u h_le
    cases h_ptr : blockingPtr u with
    | none =>
      simp [retrogradeTrace, h_ptr]
    | some p =>
      have h_lt := h_dag u p h_ptr
      omega
  | succ k ih =>
    intro u h_le
    cases h_ptr : blockingPtr u with
    | none =>
      simp [retrogradeTrace, h_ptr]
    | some p =>
      have h_lt := h_dag u p h_ptr
      have h_sub := ih p (by omega)
      simp only [retrogradeTrace, h_ptr]
      refine ⟨by omega, h_sub.2⟩

/--
  Gate 1 Countermodel (Dropping Acyclicity Breaks Root Termination):
  On a 2-cycle `0 <-> 1`, `retrogradeTrace` exhausts ANY finite budget `k` without ever
  reaching a causal root (`cyclePtr terminal ≠ none`).
-/
def cyclePtr (u : Nat) : Option Nat :=
  some (1 - u % 2)

theorem cyclic_pointer_never_terminates (k u : Nat) :
    (retrogradeTrace cyclePtr k u).1 = k ∧
    cyclePtr (retrogradeTrace cyclePtr k u).2 ≠ none := by
  induction k generalizing u with
  | zero =>
    simp [retrogradeTrace, cyclePtr]
  | succ k ih =>
    have h_sub := ih (1 - u % 2)
    simp only [retrogradeTrace, cyclePtr]
    exact ⟨by omega, h_sub.2⟩

-- ============================================================================
-- 4. Eq (3): 2nd-Order Relocation `Phi` Compatibility & Hard-Physics Boundary
-- ============================================================================

/--
  Non-Vacuous IFF Characterization of 2nd-Order Relocation `Phi`:
  For ANY non-trivial target soft rule `targetSoft`, a `ValidRelocation` (`M_new.cHard = M_old.cHard`)
  installing `targetSoft` and restoring non-empty feasibility exists IF AND ONLY IF
  `M_old.cHard` is compatible with `targetSoft` (`∃ s dx, M_old.cHard s dx ∧ targetSoft s dx`).
-/
theorem second_order_relocation_iff_target_compatible
    {Node TopoEdge State Lineage : Type}
    (M_old : DiscreteStateModel5D Node TopoEdge State Lineage)
    (targetSoft : State → Lineage → Prop) :
    (∃ M_new : DiscreteStateModel5D Node TopoEdge State Lineage,
      ValidRelocation M_old M_new ∧
      M_new.cSoft = targetSoft ∧
      ∃ s dx, IsFeasible M_new s dx) ↔
    (∃ s dx, M_old.cHard s dx ∧ targetSoft s dx) := by
  constructor
  · rintro ⟨M_new, h_reloc, h_soft_eq, s, dx, h_hard_new, h_soft_new⟩
    rw [h_reloc.preserves_hard_physics] at h_hard_new
    rw [h_soft_eq] at h_soft_new
    exact ⟨s, dx, h_hard_new, h_soft_new⟩
  · rintro ⟨s0, dx0, h_hard0, h_soft0⟩
    refine ⟨{ M_old with cSoft := targetSoft }, ⟨rfl, rfl, rfl⟩, rfl, ⟨s0, dx0, h_hard0, h_soft0⟩⟩

/-- If immutable `cHard` itself is unsatisfiable, NO `ValidRelocation` with ANY `cSoft` can restore feasibility. -/
theorem hard_infeasible_blocks_all_relocations
    {Node TopoEdge State Lineage : Type}
    (M_old M_new : DiscreteStateModel5D Node TopoEdge State Lineage)
    (h_hard_empty : ¬ ∃ s dx, M_old.cHard s dx)
    (h_reloc : ValidRelocation M_old M_new) :
    ¬ ∃ s dx, IsFeasible M_new s dx := by
  rintro ⟨s, dx, h_hard_new, _⟩
  rw [h_reloc.preserves_hard_physics] at h_hard_new
  exact h_hard_empty ⟨s, dx, h_hard_new⟩

#print axioms scalar_error_non_invertible_100_servers
#print axioms no_scalar_regime_classifier_exists
#print axioms dual_regime_complete_and_exclusive
#print axioms drop_infeasible_trigger_countermodel
#print axioms acyclic_dag_terminates_within_rank
#print axioms cyclic_pointer_never_terminates
#print axioms second_order_relocation_iff_target_compatible
#print axioms hard_infeasible_blocks_all_relocations

end Law5CausalResidual
