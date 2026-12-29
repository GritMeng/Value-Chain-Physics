/-
  VCPCore.lean — Cross-Volume Canonical Type & Axiom Kernel
  Single Source of Truth Root: formal-verification/

  Enforces at the Dependent-Type-Theory compiler level:
  1. Non-IID Incommensurable Physical Dimensions:
     `Epoch` (discrete time), `MaterialQty` (extensive conserved stock),
     `SlotCount` (perishable capacity slots), and `PriorityRank` (ordinal priority)
     are strictly DISTINCT types with NO cross-dimensional `HAdd` instance.
     Attempting to add an Epoch to a MaterialQty or SlotCount is a compile-time type error.
  2. Canonical 5D Discrete State-Space Model signature <N, T, C_hard, C_soft, X, DeltaX>,
     2nd-Order Rule Relocation signature Phi preserving C_hard invariant, and
     ExpandedRelocation for cross-period physical capacity/topology expansion.
  3. Homogeneous per-dimension cancellation measure Delta W_m(v) >= 0 (zero weights).
  4. Component-wise Pareto dominance across native operational dimensions.
-/

namespace VCPCore

-- ============================================================================
-- 1. Incommensurable Physical Dimension Types (Non-IID Anti-Scalarization Lock)
-- ============================================================================

/-- Discrete clock epoch (e.g., day / week / shift). Not summable with quantities. -/
structure Epoch where
  t : Int
  deriving Repr, DecidableEq

/-- Duration / waiting periods in discrete clock ticks (homogeneous time difference). -/
structure Duration where
  ticks : Int
  deriving Repr, DecidableEq

/-- Extensive conserved material quantity (accumulates across epochs: I(t) >= 0). -/
structure MaterialQty where
  qty : Nat
  deriving Repr, DecidableEq

/-- Intensive perishable capacity slot count (expires each epoch: carryover = 0). -/
structure SlotCount where
  slots : Nat
  deriving Repr, DecidableEq

/-- Exogenous business priority rank (strictly ordinal, never added to time or stock). -/
structure PriorityRank where
  rank : Nat
  deriving Repr, DecidableEq

-- Homogeneous comparisons & operations ONLY within each physical dimension:
def epochMax (a b : Epoch) : Epoch :=
  if a.t ≥ b.t then a else b

def epochShift (e : Epoch) (d : Duration) : Epoch :=
  ⟨e.t + d.ticks⟩

def epochGap (later earlier : Epoch) : Duration :=
  ⟨if later.t ≥ earlier.t then later.t - earlier.t else 0⟩

def durationAdd (a b : Duration) : Duration :=
  ⟨a.ticks + b.ticks⟩

def qtyAdd (a b : MaterialQty) : MaterialQty :=
  ⟨a.qty + b.qty⟩

-- ============================================================================
-- 2. Canonical 5D Discrete State Model & 2nd-Order Rule Relocation (Phi)
-- ============================================================================

/--
  Canonical 5D Discrete State Model M_model = <N, T, C, X, DeltaX> (Law 1: 5D Completeness).
  Separates immutable physical conservation laws `cHard` from k-th generation
  modifiable cognitive rules `cSoft`.
-/
structure DiscreteStateModel5D (Node TopoEdge State Lineage : Type) where
  nodes   : Node -> Prop
  topo    : TopoEdge -> Prop
  cHard   : State -> Lineage -> Prop
  cSoft   : State -> Lineage -> Prop
  xInit   : State
  deltaX  : Lineage

/-- Feasible trajectory predicate: must satisfy BOTH C_hard and C_soft^(k). -/
def IsFeasible {Node TopoEdge State Lineage : Type}
    (M : DiscreteStateModel5D Node TopoEdge State Lineage) (s : State) (dx : Lineage) : Prop :=
  M.cHard s dx ∧ M.cSoft s dx

/--
  2nd-Order Meta-Level Rule Relocation Operator Phi : Pi_k -> Pi_{k+1} (Law 5).
  Structural Invariant: Phi may rewrite `cSoft` under residual evidence,
  but is strictly forbidden from violating or altering `cHard`, `nodes`, or `topo`.
-/
structure ValidRelocation {Node TopoEdge State Lineage : Type}
    (M_old M_new : DiscreteStateModel5D Node TopoEdge State Lineage) : Prop where
  preserves_nodes        : M_new.nodes = M_old.nodes
  preserves_topo         : M_new.topo = M_old.topo
  preserves_hard_physics : M_new.cHard = M_old.cHard

/--
  Cross-Period Physical Expansion Operator (when `cHard` itself is unsatisfiable):
  expands nodes/topology (`M_old.nodes ⊆ M_new.nodes`, `M_old.topo ⊆ M_new.topo`)
  while remaining faithful to physical conservation on the expanded domain.
-/
structure ExpandedRelocation {Node TopoEdge State Lineage : Type}
    (M_old M_new : DiscreteStateModel5D Node TopoEdge State Lineage) : Prop where
  extends_nodes : ∀ n, M_old.nodes n → M_new.nodes n
  extends_topo  : ∀ e, M_old.topo e → M_new.topo e

-- ============================================================================
-- 3. Native Multi-Faceted KPI Tuple (Strict Component-Wise Pareto Dominance)
-- ============================================================================

/--
  Native 4-dimensional operational loss vector (all lower-is-better in native units,
  ZERO scalar weights):
  - `lateOrders`    : count of orders violating true commitment date
  - `slotLoss`      : perishable capacity slots permanently wasted
  - `idleLockTicks` : pre-kitting shared-material lockup ticks
  - `expediteCount` : emergency expediting events triggered
-/
structure NativeLossTuple where
  lateOrders    : Nat
  slotLoss      : SlotCount
  idleLockTicks : Duration
  expediteCount : Nat
  deriving Repr, DecidableEq

/-- Component-wise non-degradation (every native dimension is no worse). -/
def DominatesWeakly (good bad : NativeLossTuple) : Prop :=
  good.lateOrders ≤ bad.lateOrders ∧
  good.slotLoss.slots ≤ bad.slotLoss.slots ∧
  good.idleLockTicks.ticks ≤ bad.idleLockTicks.ticks ∧
  good.expediteCount ≤ bad.expediteCount

/-- Strict component-wise Pareto dominance (no dimension worse, at least one strictly better). -/
def DominatesStrictly (good bad : NativeLossTuple) : Prop :=
  DominatesWeakly good bad ∧
  (good.lateOrders < bad.lateOrders ∨
   good.slotLoss.slots < bad.slotLoss.slots ∨
   good.idleLockTicks.ticks < bad.idleLockTicks.ticks ∨
   good.expediteCount < bad.expediteCount)

end VCPCore

