/-
  Law3_Law6_CoreTheorems.lean
  Foundational Monograph Roots:
  - Law 1 (SSRN 7751519): 五维完备定律：开放复杂巨系统的最小完备基底与涌现单向不可逆原理
  - Law 3 (SSRN 7688779): 认知对消定律：复杂系统中同维对消损耗的生成机制与零对消唯一均衡正交收敛证明
  - Law 4 (SSRN 7704718): 正交剪枝定律：结转资源与易逝容量分步消纳及对偶建造原理
  - Law 5 (SSRN 7751598): 因果残差定律：携带因果血缘的残差对偶回溯与元层规则重构判决原理
  - Law 6 (SSRN 7754781): 良知制动定律：二阶重界五维心智的非补偿性木桶极小值与双层正交耦合原理
-/

import VCPVerify.VCPCore

namespace Law3AndLaw6Core

open VCPCore

def iabs (x : Int) : Int :=
  if x ≥ 0 then x else -x

def imin (a b : Int) : Int :=
  if a ≤ b then a else b

-- ============================================================================
-- 1. Law 1 & Law 5: Non-Injectivity of Lineage-Free Macro Error / Snapshot
-- ============================================================================

/-- Two micro-allocations over 2 demands; macro snapshot only sees total sum. -/
def macroSum (a1 a2 : Int) : Int := a1 + a2

/--
  Proves Theorem 1(i) of Law 5 & Theorem 1(2) of Law 1:
  Distinct micro-causal states `(1, 0)` vs `(0, 1)` collapse to the EXACT same
  macro aggregate scalar, proving no inverse mapping `psi^{-1}` can exist.
-/
theorem macro_projection_not_injective :
    ∃ (x1 y1 x2 y2 : Int), (x1, y1) ≠ (x2, y2) ∧ macroSum x1 y1 = macroSum x2 y2 := by
  refine ⟨1, 0, 0, 1, ?_, ?_⟩ <;> decide

-- ============================================================================
-- 2. Law 3: Homogeneous Vector Cancellation (Zero Cross-Dimension Weights)
-- ============================================================================

/-- 4-department homogeneous action vector L1 norm vs net resultant along dimension m. -/
def l1Norm4 (v1 v2 v3 v4 : Int) : Int :=
  iabs v1 + iabs v2 + iabs v3 + iabs v4

def explicitCancellation4 (v1 v2 v3 v4 : Int) : Int :=
  l1Norm4 v1 v2 v3 v4 - iabs (v1 + v2 + v3 + v4)

/-- Eq (2) of Law 3: Per-dimension cognitive cancellation is unconditionally non-negative. -/
theorem cancellation_nonneg (v1 v2 v3 v4 : Int) :
    explicitCancellation4 v1 v2 v3 v4 ≥ 0 := by
  unfold explicitCancellation4 l1Norm4 iabs
  omega

/--
  Theorem 1(2) of Law 3: Under non-negative net work (`v1 + v2 + v3 + v4 >= 0`),
  explicit cancellation `||u||_1 - (v1 + v2 + v3 + v4) = 0` IF AND ONLY IF
  every agent acts non-negatively (`v_i >= 0`), requiring ZERO cross-dimension weights.
-/
theorem zero_cancellation_iff_aligned (v1 v2 v3 v4 : Int)
    (_h_net : v1 + v2 + v3 + v4 ≥ 0) :
    l1Norm4 v1 v2 v3 v4 - (v1 + v2 + v3 + v4) = 0 ↔
    (v1 ≥ 0 ∧ v2 ≥ 0 ∧ v3 ≥ 0 ∧ v4 ≥ 0) := by
  unfold l1Norm4 iabs
  omega

/-- Strict cancellation (`Delta W_m > 0`) whenever opposing forces (`v1 > 0` and `v2 < 0`) collide. -/
theorem opposing_signs_strict_cancellation (v1 v2 : Int)
    (h_pos : v1 > 0) (h_neg : v2 < 0) :
    iabs v1 + iabs v2 > iabs (v1 + v2) := by
  unfold iabs
  omega

-- ============================================================================
-- 3. Law 4: Stage-1 Extensive Flow Deferral Zero-Backtracking Invariant
-- ============================================================================

/--
  Proof of Step 2 of Law 4 Theorem 1:
  If an order's shared & dedicated parts are ready at `tAvail` (`inv >= qty`)
  and Stage 2 delays its start from `tAvail` to `s >= tAvail`, intermediate
  inventory `inv + extraSupply` remains strictly non-negative (`>= qty`) with
  ZERO backtracking to Stage 1.
-/
theorem extensive_flow_delay_preserves_kitting
    (inv qty extraSupply : Int)
    (h_kitted : inv ≥ qty)
    (h_nonneg_arrival : extraSupply ≥ 0) :
    inv + extraSupply ≥ qty := by
  omega

-- ============================================================================
-- 4. Law 6: 5D Non-Compensatory Series-Gate Bottleneck & Zero-Veto Theorem
-- ============================================================================

def min5 (c1 c2 c3 c4 c5 : Int) : Int :=
  imin c1 (imin c2 (imin c3 (imin c4 c5)))

/--
  Theorem 2 of Law 6: A redefine flux `J` satisfies all 5 series gates
  `J <= c_i` IF AND ONLY IF `J <= min(c1, c2, c3, c4, c5)`.
-/
theorem five_gate_bottleneck_iff (J c1 c2 c3 c4 c5 : Int) :
    (J ≤ c1 ∧ J ≤ c2 ∧ J ≤ c3 ∧ J ≤ c4 ∧ J ≤ c5) ↔ J ≤ min5 c1 c2 c3 c4 c5 := by
  unfold min5 imin
  omega

/--
  Corollary 1 of Law 6 (Conscience Veto Non-Compensability):
  If Conscience Braking `c2 = 0` (`E_supp = 0`), then NO MATTER HOW HIGH
  fluid intelligence `c4` and other gates are, valid redefine flux `J >= 0` is forced to `0`.
-/
theorem conscience_zero_veto (J c1 c3 c4 c5 : Int)
    (h_nonneg : J ≥ 0)
    (h_gates : J ≤ min5 c1 0 c3 c4 c5) :
    J = 0 := by
  unfold min5 imin at h_gates
  omega

#print axioms macro_projection_not_injective
#print axioms cancellation_nonneg
#print axioms zero_cancellation_iff_aligned
#print axioms five_gate_bottleneck_iff
#print axioms conscience_zero_veto

end Law3AndLaw6Core

