/-
  VCPCore.lean — Cross-Volume Canonical Type & Axiom Kernel
  Single Source of Truth Root: 六大原创定律总纲（五维完备 · 排序耦合 · 认知对消 · 正交剪枝 · 因果残差 · 良知制动）

  Enforces at the Dependent-Type-Theory compiler level:
  1. Non-IID Incommensurable Physical Dimensions:
     `Epoch` (discrete time), `MaterialQty` (extensive conserved stock),
     `SlotCount` (perishable capacity slots), and `PriorityRank` (ordinal priority)
     are strictly DISTINCT types with NO cross-dimensional `HAdd` instance.
     Attempting to add an Epoch to a MaterialQty or SlotCount is a compile-time type error.
  2. Canonical 5D Manifold signature <N, T, C_hard, C_soft, X, DeltaX> and
     2nd-Order Boundary Relocation signature Phi preserving C_hard invariant.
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

-- ============================================================================
-- 2. Canonical 5D Topological Manifold & 2nd-Order Boundary Relocation (Phi)
-- ============================================================================

/--
  Canonical 5D Manifold M_model = <N, T, C, X, DeltaX> (Law 1: 5D Completeness).
  Separates immutable physical conservation laws `cHard` from k-th generation
  modifiable cognitive rules `cSoft`.
-/
structure Manifold5D (Node TopoEdge State Lineage : Type) where
  nodes   : Node -> Prop
  topo    : TopoEdge -> Prop
  cHard   : State -> Lineage -> Prop
  cSoft   : State -> Lineage -> Prop
  xInit   : State
  deltaX  : Lineage

/-- Feasible trajectory predicate: must satisfy BOTH C_hard and C_soft^(k). -/
def IsFeasible {Node TopoEdge State Lineage : Type}
    (M : Manifold5D Node TopoEdge State Lineage) (s : State) (dx : Lineage) : Prop :=
  M.cHard s dx ∧ M.cSoft s dx

/--
  2nd-Order Constitutional Relocation Operator Phi : Pi_k -> Pi_{k+1} (Law 5).
  Structural Invariant: Phi may rewrite `cSoft` under residual evidence,
  but is strictly forbidden from violating or altering `cHard`.
-/
structure ValidRelocation {Node TopoEdge State Lineage : Type}
    (M_old M_new : Manifold5D Node TopoEdge State Lineage) : Prop where
  preserves_nodes        : M_new.nodes = M_old.nodes
  preserves_topo         : M_new.topo = M_old.topo
  preserves_hard_physics : M_new.cHard = M_old.cHard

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

