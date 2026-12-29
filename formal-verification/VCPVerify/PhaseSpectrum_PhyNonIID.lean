/-
  PhaseSpectrum_PhyNonIID.lean
  Independent Formal Monograph Extension:
  formal-verification/
  Handoff Origin: Foundational-Spec (Non-Invasive Extension on top of VCPCore)

  Machine-checked proofs (Zero `sorry`, Zero custom `axiom`, 100% `#print axioms`):
  1. Water-Level Threshold Phase Transition IFF (Theorem — NOT an extra axiom):
     - `water_level_decoupling_iff_abundant`: for live shared pool (`cap > 0, d1 > 0, d2 > 0`),
       `Omega_feas = Omega_1 x Omega_2` IF AND ONLY IF `cap >= d1 + d2`;
     - `scarcity_triggers_strict_non_factorization_iff`: strict inclusion `Omega_feas ⊂neq Omega_1 x Omega_2`
       IF AND ONLY IF `cap < d1 + d2`;
     - `dead_pool_zero_cap_countermodel`: Gate 1 proof that `cap > 0` is strictly non-redundant.
  2. Statistical Common-Cause Non-IID vs Physical Intervention Coupling (Cut 2 Separation):
     - `common_cause_statistical_non_iid_without_intervention_coupling`: concrete typed witness
       (`coldDrink : MaterialQty` vs `heatstroke : Nat` under common cause `heatwave`) where
       statistical coupling & heterogeneity hold, yet physical intervention leaves `heatstroke` invariant.
  3. Non-Commutative Discrete Exclusive Sequencing vs Abundant Commutativity (Cut 3 Separation):
     - `abundant_stock_allocation_commutes`: when `stock >= needA + needB`, `opB (opA st) = opA (opB st)`;
     - `scarce_stock_allocation_non_commutative`: when `0 < stock < needA + needB`, `opB (opA st) != opA (opB st)`.
  4. 5-Axis 32-Combination Boolean Hypercube `{0,1}^5`, Top Vertex & 5-Layer Strict Set Inclusion:
     - `top_vertex_dominates_all_32_regimes`, `hypercube_has_exact_32_distinct_regimes`,
       `every_coord_in_all32`;
     - `five_layer_inclusion_chain` and `five_layer_strict_separation_witnesses`
       (`¬I∨¬ID ⊃neq ¬I∧¬ID ⊃neq PhyNonIID ⊃neq OCGS ⊃neq ControlledOCGS`).
  5. High-Dim-to-Low-Dim Projection & Relaxation Hereditariness + Upward-Lifting Refutation:
     - `projection_feasibility_and_zero_cancellation_hereditary`: reducing dimensions `D' ⊆ D`
       strictly preserves feasibility AND zero intra-dimensional cancellation (`Delta W_m = 0`);
     - `capacity_relaxation_and_scale_shrink_hereditary`: relaxing shared capacity or shrinking scale
       strictly preserves feasibility and real-time computability `tWall n <= tauPhy`;
     - `upward_lifting_failure_countermodel`: Gate 1 proof that the converse (lifting low-dim to high-dim) fails.
-/

import VCPVerify.VCPCore
import VCPVerify.Law3_CognitiveCancellation
import VCPVerify.Treatise12_SecondRenaissance

namespace PhaseSpectrumPhyNonIID

open VCPCore
open Law3CognitiveCancellation
open Treatise12SecondRenaissance

-- ============================================================================
-- 1. Water-Level Threshold Phase Transition IFF (Derived Theorem, Zero Extra Axioms)
-- ============================================================================

/-- Local feasible box for demand `d` under single-silo capacity visibility `cap`. -/
def InDemandBox (x d cap : Int) : Prop :=
  0 ≤ x ∧ x ≤ d ∧ x ≤ cap

/-- Joint feasible domain under finite shared exclusive capacity `cap`. -/
def InJointPool (x1 x2 d1 d2 cap : Int) : Prop :=
  InDemandBox x1 d1 cap ∧ InDemandBox x2 d2 cap ∧ x1 + x2 ≤ cap

/--
  Water-Level Decoupling IFF:
  On any live shared exclusive pool (`cap > 0`) serving positive demands (`d1 > 0, d2 > 0`),
  the joint feasible domain factorizes into the Cartesian product `Omega_1 x Omega_2`
  IF AND ONLY IF total supply is abundant (`cap >= d1 + d2`).
-/
theorem water_level_decoupling_iff_abundant (d1 d2 cap : Int)
    (hd1 : d1 > 0) (hd2 : d2 > 0) (hcap : cap > 0) :
    (∀ x1 x2 : Int, InDemandBox x1 d1 cap ∧ InDemandBox x2 d2 cap → InJointPool x1 x2 d1 d2 cap) ↔
      cap ≥ d1 + d2 := by
  constructor
  · intro h_fact
    by_cases h1 : d1 ≤ cap
    · by_cases h2 : d2 ≤ cap
      · have hb : InDemandBox d1 d1 cap ∧ InDemandBox d2 d2 cap := by
          unfold InDemandBox; omega
        have hj := h_fact d1 d2 hb
        unfold InJointPool at hj
        omega
      · have hb : InDemandBox d1 d1 cap ∧ InDemandBox cap d2 cap := by
          unfold InDemandBox; omega
        have hj := h_fact d1 cap hb
        unfold InJointPool at hj
        omega
    · by_cases h2 : d2 ≤ cap
      · have hb : InDemandBox cap d1 cap ∧ InDemandBox d2 d2 cap := by
          unfold InDemandBox; omega
        have hj := h_fact cap d2 hb
        unfold InJointPool at hj
        omega
      · have hb : InDemandBox cap d1 cap ∧ InDemandBox cap d2 cap := by
          unfold InDemandBox; omega
        have hj := h_fact cap cap hb
        unfold InJointPool at hj
        omega
  · intro h_abund x1 x2 h_box
    unfold InJointPool InDemandBox at *
    omega

/--
  Scarcity-Triggered Strong Coupling IFF:
  A strict difference set (`Omega_feas ⊂neq Omega_1 x Omega_2`, i.e., locally feasible pair
  violating global joint conservation) exists IF AND ONLY IF `cap < d1 + d2`.
-/
theorem scarcity_triggers_strict_non_factorization_iff (d1 d2 cap : Int)
    (hd1 : d1 > 0) (hd2 : d2 > 0) (hcap : cap > 0) :
    (∃ x1 x2 : Int, (InDemandBox x1 d1 cap ∧ InDemandBox x2 d2 cap) ∧
      ¬ InJointPool x1 x2 d1 d2 cap) ↔ cap < d1 + d2 := by
  constructor
  · rintro ⟨x1, x2, h_box, h_not⟩
    by_cases h_ge : cap ≥ d1 + d2
    · have h_fact := (water_level_decoupling_iff_abundant d1 d2 cap hd1 hd2 hcap).mpr h_ge
      exact False.elim (h_not (h_fact x1 x2 h_box))
    · omega
  · intro h_scarce
    by_cases h1 : d1 ≤ cap
    · by_cases h2 : d2 ≤ cap
      · refine ⟨d1, d2, ?_, ?_⟩ <;> simp only [InJointPool, InDemandBox] <;> omega
      · refine ⟨d1, cap, ?_, ?_⟩ <;> simp only [InJointPool, InDemandBox] <;> omega
    · by_cases h2 : d2 ≤ cap
      · refine ⟨cap, d2, ?_, ?_⟩ <;> simp only [InJointPool, InDemandBox] <;> omega
      · refine ⟨cap, cap, ?_, ?_⟩ <;> simp only [InJointPool, InDemandBox] <;> omega

/--
  Gate 1 Hilbert Independence Witness for `cap > 0`:
  At `cap = 0` (dead pool), `cap < d1 + d2` yet `Omega_1 = Omega_2 = {0}`, so factorization
  trivially holds without abundance.
-/
theorem dead_pool_zero_cap_countermodel :
    (0 : Int) < 1 + 1 ∧
    (∀ x1 x2 : Int, InDemandBox x1 1 0 ∧ InDemandBox x2 1 0 → InJointPool x1 x2 1 1 0) := by
  constructor
  · omega
  · intro x1 x2 h
    unfold InJointPool InDemandBox at *
    omega

-- ============================================================================
-- 2. Cut 2 Separation: Statistical Common-Cause Non-IID vs Intervention Coupling
-- ============================================================================

/-- Observable 1 (conserved stock): cold drink sales volume driven by heatwave and shop status. -/
def coldDrinkSales (heatwave shopOpen : Bool) : MaterialQty :=
  ⟨if shopOpen && heatwave then 100 else 0⟩

/-- Observable 2 (clinical event count): heatstroke ER visits driven purely by heatwave. -/
def heatstrokeVisits (heatwave _shopOpen : Bool) : Nat :=
  if heatwave then 20 else 0

/--
  Gate 1 Separation Witness (Statistical Complete Non-IID + Reichenbach Common Cause
  does NOT imply Physical Intervention-Propagating Coupling):
  1) Under normal operation (`shopOpen = true`), `coldDrinkSales` and `heatstrokeVisits`
     co-vary strictly via common cause `heatwave` (non-independent + heterogeneous types);
  2) Physically intervening to shut drink shops (`shopOpen : true -> false`) changes
     `coldDrinkSales` (`100 -> 0`) yet leaves `heatstrokeVisits` invariant for ALL `heatwave`.
-/
theorem common_cause_statistical_non_iid_without_intervention_coupling :
    (coldDrinkSales true true ≠ coldDrinkSales false true) ∧
    (heatstrokeVisits true true ≠ heatstrokeVisits false true) ∧
    (coldDrinkSales true false ≠ coldDrinkSales true true) ∧
    (∀ h : Bool, heatstrokeVisits h false = heatstrokeVisits h true) := by
  decide

-- ============================================================================
-- 3. Cut 3 Separation: Discrete Exclusive Sequencing Non-Commutativity
-- ============================================================================

/-- Strongly typed shared-stock allocation state built directly on `VCPCore.MaterialQty`. -/
structure PoolState where
  stock  : MaterialQty
  allocA : MaterialQty
  allocB : MaterialQty
  deriving Repr, DecidableEq

def nmin (a b : Nat) : Nat :=
  if a ≤ b then a else b

def opAllocA (needA : MaterialQty) (st : PoolState) : PoolState :=
  let g := nmin st.stock.qty needA.qty
  ⟨⟨st.stock.qty - g⟩, ⟨st.allocA.qty + g⟩, st.allocB⟩

def opAllocB (needB : MaterialQty) (st : PoolState) : PoolState :=
  let g := nmin st.stock.qty needB.qty
  ⟨⟨st.stock.qty - g⟩, st.allocA, ⟨st.allocB.qty + g⟩⟩

/--
  Abundant Water-Level Commutativity:
  When `stock >= needA + needB`, allocation operators strictly commute (`T_B ∘ T_A = T_A ∘ T_B`).
-/
theorem abundant_stock_allocation_commutes (needA needB : MaterialQty) (st : PoolState)
    (h_abund : st.stock.qty ≥ needA.qty + needB.qty) :
    opAllocB needB (opAllocA needA st) = opAllocA needA (opAllocB needB st) := by
  rcases st with ⟨⟨s⟩, ⟨a⟩, ⟨b⟩⟩
  rcases needA with ⟨na⟩
  rcases needB with ⟨nb⟩
  dsimp only [opAllocA, opAllocB] at *
  have h1 : nmin s na = na := by unfold nmin; split <;> omega
  have h2 : nmin (s - na) nb = nb := by unfold nmin; split <;> omega
  have h3 : nmin s nb = nb := by unfold nmin; split <;> omega
  have h4 : nmin (s - nb) na = na := by unfold nmin; split <;> omega
  rw [h1, h2, h3, h4]
  simp only [PoolState.mk.injEq, MaterialQty.mk.injEq, and_true]
  omega

/--
  Scarce Water-Level Non-Commutativity:
  When `needA > 0, needB > 0` and `0 < stock < needA + needB`, allocation order strictly
  alters the terminal physical state (`T_B ∘ T_A ≠ T_A ∘ T_B`).
-/
theorem scarce_stock_allocation_non_commutative (needA needB : MaterialQty) (st : PoolState)
    (hA : needA.qty > 0) (hB : needB.qty > 0)
    (h_pos : st.stock.qty > 0) (h_scarce : st.stock.qty < needA.qty + needB.qty) :
    opAllocB needB (opAllocA needA st) ≠ opAllocA needA (opAllocB needB st) := by
  intro h_eq
  rcases st with ⟨⟨s⟩, ⟨a⟩, ⟨b⟩⟩
  rcases needA with ⟨na⟩
  rcases needB with ⟨nb⟩
  dsimp only [opAllocA, opAllocB] at *
  simp only [PoolState.mk.injEq, MaterialQty.mk.injEq] at h_eq
  have hA_eq := h_eq.2.1
  unfold nmin at hA_eq
  split at hA_eq <;> split at hA_eq <;> split at hA_eq <;> omega

-- ============================================================================
-- 4. 5-Axis 32-Combination Boolean Hypercube & 5-Layer Strict Set Inclusion
-- ============================================================================

/-- 5 independent structural switches spanning all 32 complexity regimes `{0,1}^5`. -/
structure ComplexityCoord where
  coupled       : Bool  -- 1: finite exclusive / AND-kitting coupling
  heterogeneous : Bool  -- 2: incommensurable multi-dim + stock/flux split
  dynamicNonCom : Bool  -- 3: cross-period non-commutative dynamics in tau_phy
  giantScale    : Bool  -- 4: scale >> 4 +- 1 working memory limit
  openAgentic   : Bool  -- 5: open regime shifts + strategic human gaming
  deriving Repr, DecidableEq

def boolLe (a b : Bool) : Prop := a = true → b = true

def coordLe (a b : ComplexityCoord) : Prop :=
  boolLe a.coupled b.coupled ∧
  boolLe a.heterogeneous b.heterogeneous ∧
  boolLe a.dynamicNonCom b.dynamicNonCom ∧
  boolLe a.giantScale b.giantScale ∧
  boolLe a.openAgentic b.openAgentic

/-- Unique apex vertex `(1, 1, 1, 1, 1)`: human-involving heterogeneous strongly-coupled OCGS. -/
def topVertex : ComplexityCoord := ⟨true, true, true, true, true⟩

theorem top_vertex_dominates_all_32_regimes (v : ComplexityCoord) :
    coordLe v topVertex := by
  unfold coordLe boolLe topVertex
  exact ⟨fun _ => rfl, fun _ => rfl, fun _ => rfl, fun _ => rfl, fun _ => rfl⟩

def bools : List Bool := [false, true]

def all32Coords : List ComplexityCoord :=
  bools.flatMap fun c =>
    bools.flatMap fun h =>
      bools.flatMap fun d =>
        bools.flatMap fun g =>
          bools.map fun o => ⟨c, h, d, g, o⟩

theorem hypercube_has_exact_32_distinct_regimes :
    all32Coords.length = 32 ∧ all32Coords.Nodup := by
  decide

theorem every_coord_in_all32 (v : ComplexityCoord) : v ∈ all32Coords := by
  rcases v with ⟨c, h, d, g, o⟩
  cases c <;> cases h <;> cases d <;> cases g <;> cases o <;> decide

/-- Structural profile for the 5-layer strict inclusion hierarchy. -/
structure SysProfile where
  nonI              : Bool
  nonID             : Bool
  interventional    : Bool
  exclusiveTime     : Bool
  giantScale        : Bool
  openSystem        : Bool
  manMadeGovernable : Bool
  deriving Repr, DecidableEq

def isNonIIDBroad (p : SysProfile) : Prop := p.nonI = true ∨ p.nonID = true
def isStatCompleteNonIID (p : SysProfile) : Prop := p.nonI = true ∧ p.nonID = true
def isPhyCompleteNonIID (p : SysProfile) : Prop :=
  isStatCompleteNonIID p ∧ p.interventional = true ∧ p.exclusiveTime = true
def isOCGS (p : SysProfile) : Prop :=
  isPhyCompleteNonIID p ∧ p.giantScale = true ∧ p.openSystem = true
def isControlledOCGS (p : SysProfile) : Prop :=
  isOCGS p ∧ p.manMadeGovernable = true

theorem five_layer_inclusion_chain (p : SysProfile) :
    (isControlledOCGS p → isOCGS p) ∧
    (isOCGS p → isPhyCompleteNonIID p) ∧
    (isPhyCompleteNonIID p → isStatCompleteNonIID p) ∧
    (isStatCompleteNonIID p → isNonIIDBroad p) := by
  refine ⟨fun h => h.1, fun h => h.1, fun h => h.1, fun h => Or.inl h.1⟩

/-- Concrete Gate 1 witnesses proving all 4 inclusions are STRICT (`⊃neq`) and Level 5 is non-empty. -/
theorem five_layer_strict_separation_witnesses :
    let isingCA          : SysProfile := ⟨true, false, true, true, true, false, false⟩
    let coldDrinkStat    : SysProfile := ⟨true, true, false, false, false, true, false⟩
    let micro2x3Slice    : SysProfile := ⟨true, true, true, true, false, false, true⟩
    let naturalRainforest : SysProfile := ⟨true, true, true, true, true, true, false⟩
    let governedOCGS     : SysProfile := ⟨true, true, true, true, true, true, true⟩
    (isNonIIDBroad isingCA ∧ ¬ isStatCompleteNonIID isingCA) ∧
    (isStatCompleteNonIID coldDrinkStat ∧ ¬ isPhyCompleteNonIID coldDrinkStat) ∧
    (isPhyCompleteNonIID micro2x3Slice ∧ ¬ isOCGS micro2x3Slice) ∧
    (isOCGS naturalRainforest ∧ ¬ isControlledOCGS naturalRainforest) ∧
    isControlledOCGS governedOCGS := by
  simp only [isControlledOCGS, isOCGS, isPhyCompleteNonIID, isStatCompleteNonIID, isNonIIDBroad]
  decide

-- ============================================================================
-- 5. High-Dim-to-Low-Dim Projection & Relaxation Hereditariness + Converse Refutation
-- ============================================================================

/--
  Projection Hereditariness Theorem (High-Dim Solution -> Any Lower-Dim Subset):
  If a trajectory `s` and multi-agent action profile `acts` simultaneously satisfy
  feasibility and forward-aligned non-negative net work across ALL dimensions in `inFull`,
  then projecting onto ANY reduced dimension subset `inSub ⊆ inFull` strictly preserves:
  (1) Feasibility on every surviving dimension;
  (2) Zero intra-dimensional cognitive cancellation (`Delta W_m = 0`) on every surviving dimension.
-/
theorem projection_feasibility_and_zero_cancellation_hereditary
    {State Dim : Type}
    (Feas : Dim → State → Prop)
    (inSub inFull : Dim → Prop)
    (h_sub : ∀ m, inSub m → inFull m)
    (s : State) (acts : Dim → List Int)
    (h_feas_full : ∀ m, inFull m → Feas m s)
    (h_net_full  : ∀ m, inFull m → listNet (acts m) ≥ 0)
    (h_fwd_full  : ∀ m, inFull m → ∀ v ∈ acts m, v ≥ 0) :
    (∀ m, inSub m → Feas m s) ∧
    (∀ m, inSub m → listL1 (acts m) - iabs (listNet (acts m)) = 0) := by
  constructor
  · intro m hm
    exact h_feas_full m (h_sub m hm)
  · intro m hm
    have hf := h_sub m hm
    exact (list_zero_cancellation_iff_all_nonneg (acts m) (h_net_full m hf)).mpr (h_fwd_full m hf)

/--
  Capacity-Relaxation & Scale-Reduction Hereditariness Theorem:
  (1) Relaxing shared exclusive capacity (`cap <= cap'`) strictly preserves global feasibility;
  (2) Shrinking problem scale (`nSub <= nFull`) under a monotone polynomial complexity envelope
      strictly preserves real-time physical-window computability (`tWall nSub <= tauPhy`).
-/
theorem capacity_relaxation_and_scale_shrink_hereditary
    (x1 x2 cap cap' : Int)
    (h_relax : cap ≤ cap')
    (h_glob  : InGlobalShared x1 x2 cap)
    (tBar tWall : Nat → Int) (cHw tauPhy : Int) (nSub nFull : Nat)
    (h_hw   : cHw ≥ 0)
    (h_mono : ∀ a b : Nat, a ≤ b → tBar a ≤ tBar b)
    (h_wall : tWall nSub ≤ cHw * tBar nSub)
    (h_full : cHw * tBar nFull ≤ tauPhy)
    (h_le   : nSub ≤ nFull) :
    InGlobalShared x1 x2 cap' ∧ tWall nSub ≤ tauPhy := by
  constructor
  · unfold InGlobalShared at *
    omega
  · exact second_renaissance_realtime_scale_bound tBar tWall cHw tauPhy nSub nFull
      h_hw h_mono h_wall h_full h_le

/--
  Gate 1 Converse Refutation (Upward Lifting Fails):
  A solution that is feasible and zero-cancellation on a 1D subset (`false` = material-only)
  fails feasibility AND incurs positive cancellation (`Delta W = 2 > 0`) upon lifting to
  the 2D coupled set (`true` = shared perishable slot).
-/
theorem upward_lifting_failure_countermodel :
    let Feas : Bool → Bool → Prop := fun dim _ => dim = false
    let inSub : Bool → Prop := fun dim => dim = false
    let inFull : Bool → Prop := fun _ => True
    let acts : Bool → List Int := fun dim => if dim = false then [1, 0] else [1, -1]
    (∀ m, inSub m → inFull m) ∧
    (∀ m, inSub m → Feas m true) ∧
    (∀ m, inSub m → listL1 (acts m) - iabs (listNet (acts m)) = 0) ∧
    (¬ ∀ m, inFull m → Feas m true) ∧
    (listL1 (acts true) - iabs (listNet (acts true)) = 2) := by
  decide

-- ============================================================================
-- 6. Occam-Minimal 3-Predicate Base `D_PC_NonIID` & 2x2 Topology-Objective Matrix
-- ============================================================================

/--
  Occam-minimal profile refining broad statistical Non-IID (`D_NonIID`) via three
  mutually independent physical predicates `(C1, C2, C3)` into `D_PC_NonIID`.
-/
structure PCNonIIDProfile where
  statNonIID        : Bool  -- Broad statistical Non-IID (Non-I ∧ Non-ID)
  c1CausalExclNet   : Bool  -- (C1) Omega_feas ⊂neq ∏ Omega_i (scarce shared network)
  c2NonScalarizable : Bool  -- (C2) M >= 2 incommensurable dims, no physical linear scalar J
  c3FiniteWindow    : Bool  -- (C3) Discrete clock & T_wall(N) <= tau_phy < +infty
  deriving Repr, DecidableEq

def inDNonIID (p : PCNonIIDProfile) : Prop := p.statNonIID = true

def inDPCNonIID (p : PCNonIIDProfile) : Prop :=
  inDNonIID p ∧ p.c1CausalExclNet = true ∧ p.c2NonScalarizable = true ∧ p.c3FiniteWindow = true

/--
  Strict Subset & Gate 1 Hilbert 3-Predicate Independence (`1 positive + 4 ablation witnesses`):
  `D_PC_NonIID ⊂neq D_NonIID`, and dropping any single predicate `(C1)`, `(C2)`, or `(C3)`
  exits `D_PC_NonIID` into a distinct degenerate regime.
-/
theorem pc_non_iid_strict_subset_and_hilbert_independence :
    let wPos      : PCNonIIDProfile := ⟨true, true, true, true⟩
    let wStatOnly : PCNonIIDProfile := ⟨true, false, false, false⟩
    let wDropC1   : PCNonIIDProfile := ⟨true, false, true, true⟩   -- Cell 2: disjoint trees + multi-obj
    let wDropC2   : PCNonIIDProfile := ⟨true, true, false, true⟩   -- Cell 3: scarce net + single scalar
    let wDropC3   : PCNonIIDProfile := ⟨true, true, true, false⟩   -- Offline unbounded horizon
    (∀ p : PCNonIIDProfile, inDPCNonIID p → inDNonIID p) ∧
    inDPCNonIID wPos ∧
    (inDNonIID wStatOnly ∧ ¬ inDPCNonIID wStatOnly) ∧
    (inDNonIID wDropC1 ∧ ¬ inDPCNonIID wDropC1) ∧
    (inDNonIID wDropC2 ∧ ¬ inDPCNonIID wDropC2) ∧
    (inDNonIID wDropC3 ∧ ¬ inDPCNonIID wDropC3) := by
  refine ⟨fun _ h => h.1, ?_⟩
  simp only [inDPCNonIID, inDNonIID]
  decide

/--
  2x2 Matrix Cell 2 (`¬C1 ∧ C2` — Disjoint Independent Trees + Incommensurable Multi-Objectives):
  When two demands run on disjoint/abundant local pools (`cap1 >= d1, cap2 >= d2`, zero shared
  bottleneck), the joint domain factorizes and `(x1, x2) = (d1, d2)` with zero idle pre-lock
  `(w1, w2) = (0, 0)` simultaneously attains the coordinate-wise lower bound `(0, 0)` across
  every incommensurable dimension, invariant to any positive artificial weights `(alpha, beta > 0)`.
-/
theorem disjoint_trees_multi_objective_simultaneous_utopia
    (d1 d2 cap1 cap2 x1 x2 w1 w2 alpha beta : Int)
    (hd1 : d1 > 0) (hd2 : d2 > 0)
    (hc1 : cap1 ≥ d1) (hc2 : cap2 ≥ d2)
    (hb1 : InDemandBox x1 d1 cap1) (hb2 : InDemandBox x2 d2 cap2)
    (hw1 : w1 ≥ 0) (hw2 : w2 ≥ 0)
    (ha  : alpha > 0) (hb : beta > 0) :
    InDemandBox d1 d1 cap1 ∧ InDemandBox d2 d2 cap2 ∧
    ((d1 - d1) + (d2 - d2) = 0) ∧
    ((d1 - d1) + (d2 - d2) ≤ (d1 - x1) + (d2 - x2)) ∧
    (0 ≤ w1 + w2) ∧
    (alpha * 0 + beta * 0 ≤ alpha * ((d1 - x1) + (d2 - x2)) + beta * (w1 + w2)) := by
  unfold InDemandBox at *
  refine ⟨by omega, by omega, by omega, by omega, by omega, ?_⟩
  have h_short : (d1 - x1) + (d2 - x2) ≥ 0 := by omega
  have h_waste : w1 + w2 ≥ 0 := by omega
  have h_t1 : 0 ≤ alpha * ((d1 - x1) + (d2 - x2)) := Int.mul_nonneg (by omega) h_short
  have h_t2 : 0 ≤ beta * (w1 + w2) := Int.mul_nonneg (by omega) h_waste
  omega

/--
  2x2 Matrix Cell 3 (`C1 ∧ ¬C2` — Scarce Shared Network + Single Homogeneous Scalar Objective):
  On a scarce shared pool (`0 < cap < d1 + d2`), if performance reduces to a single homogeneous
  additive scalar `J(x1, x2) = c * (x1 + x2)` with `c > 0`, then any work-conserving allocation
  saturating `x1* + x2* = cap` achieves the exact well-defined global scalar optimum over `InJointPool`.
-/
theorem scarce_network_single_scalar_has_consistent_optimum
    (d1 d2 cap x1s x2s y1 y2 c : Int)
    (hc   : c > 0)
    (hsat : x1s + x2s = cap)
    (hy   : InJointPool y1 y2 d1 d2 cap) :
    c * (y1 + y2) ≤ c * (x1s + x2s) := by
  unfold InJointPool InDemandBox at hy
  have h_diff : 0 ≤ (x1s + x2s) - (y1 + y2) := by omega
  have h_prod : 0 ≤ c * ((x1s + x2s) - (y1 + y2)) := Int.mul_nonneg (by omega) h_diff
  rw [Int.mul_sub] at h_prod
  omega

/--
  2x2 Matrix Cell 4 (`C1 ∧ C2` — Scarce Shared Network + Incommensurable Multi-Objectives):
  Under shared scarcity with two non-dominated incommensurable loss vectors
  `lossA = (0, 2)` vs `lossB = (1, 0)` (e.g., delivery-tick breach vs perished-slot waste),
  linear scalarization `w1 * L1 + w2 * L2` strictly flips its optimum across positive weight
  choices (`(3, 1)` selects `A`, `(1, 1)` selects `B`), refuting weight-invariant scalar problem definition.
-/
theorem scarce_network_incommensurable_no_weight_free_scalar :
    let lossA1 : Int := 0
    let lossA2 : Int := 2
    let lossB1 : Int := 1
    let lossB2 : Int := 0
    let wP1 : Int := 3; let wP2 : Int := 1
    let wQ1 : Int := 1; let wQ2 : Int := 1
    (wP1 > 0 ∧ wP2 > 0 ∧ wQ1 > 0 ∧ wQ2 > 0) ∧
    (wP1 * lossA1 + wP2 * lossA2 < wP1 * lossB1 + wP2 * lossB2) ∧
    (wQ1 * lossB1 + wQ2 * lossB2 < wQ1 * lossA1 + wQ2 * lossA2) := by
  decide

#print axioms water_level_decoupling_iff_abundant
#print axioms scarcity_triggers_strict_non_factorization_iff
#print axioms dead_pool_zero_cap_countermodel
#print axioms common_cause_statistical_non_iid_without_intervention_coupling
#print axioms abundant_stock_allocation_commutes
#print axioms scarce_stock_allocation_non_commutative
#print axioms top_vertex_dominates_all_32_regimes
#print axioms hypercube_has_exact_32_distinct_regimes
#print axioms every_coord_in_all32
#print axioms five_layer_inclusion_chain
#print axioms five_layer_strict_separation_witnesses
#print axioms projection_feasibility_and_zero_cancellation_hereditary
#print axioms capacity_relaxation_and_scale_shrink_hereditary
#print axioms upward_lifting_failure_countermodel
#print axioms pc_non_iid_strict_subset_and_hilbert_independence
#print axioms disjoint_trees_multi_objective_simultaneous_utopia
#print axioms scarce_network_single_scalar_has_consistent_optimum
#print axioms scarce_network_incommensurable_no_weight_free_scalar

end PhaseSpectrumPhyNonIID
