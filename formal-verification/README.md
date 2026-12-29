# Formal Verification Suite (Lean 4 + Z3 SMT) — Value Chain Physics & Six Foundational Laws

This directory contains the standalone **Lean 4** (`v4.36.0`) strongly typed machine-checked proof kernel and the self-contained **Z3 SMT / Hilbert Independence** verification suite for the 12 foundational treatises, Six Foundational Laws, and the Physical Strongly Coupled Non-IID Phase Spectrum (`D_PC-NonIID`).

## Architecture (14 Lean 4 Modules · 167 Machine-Checked Theorems · `0 sorry` · `0` Custom Axioms)

All 14 modules compile against a single strongly typed Non-IID kernel (`VCPVerify.VCPCore`) with **zero `sorry` placeholders** and **zero custom axioms**:

- `VCPVerify/VCPCore.lean`: Strongly typed incommensurable physical dimensions (`Epoch`, `MaterialQty`, `SlotCount`, `PriorityRank`) preventing invalid cross-dimensional scalar addition at compile time.
- `VCPVerify/Law1_5DCompleteness.lean` – `Law6_ConscienceBraking.lean`: Machine-checked proofs for all Six Foundational Laws (*5D Completeness, Sequencing Coupling, Cognitive Cancellation, Orthogonal Pruning, Causal Residual, Conscience Braking*).
- `VCPVerify/Treatise7_ValueChainPhysics.lean` – `Treatise12_SecondRenaissance.lean`: Machine-checked proofs for the six foundational meta-science monographs (*Value Chain Physics, OCGS Isomorphism, Living Expression & Closed-Loop Computability, 5D Mind Model, Order Principles, The Second Renaissance*).
- `VCPVerify/PhaseSpectrum_PhyNonIID.lean`: Machine-checked proofs for the 5-layer strict inclusion chain (`L1 ⊋ L2 ⊋ L3 ⊋ L4 ⊋ L5`), `D_PC-NonIID ⊊ D_Non-IID` three-predicate Hilbert independence, water-level phase-transition & non-commutativity IFF theorems, 2×2 solver boundary matrix, and the 32-state `(0, 1)^5` Boolean lattice downward hereditary projection theorem.
- `verify_z3_and_hilbert_gates.py`: Zero-randomness Z3 SMT unbounded integer / `QF_NRA` / symbolic `2^25` bipartite counterexample hunt and Hilbert premise-independence verification script.

## Reproduction

```bash
# 1. Machine-check all 14 Lean 4 modules (167 theorems, 0 sorry)
cd formal-verification
lake build

# 2. Run Z3 SMT & Hilbert Independence gates (requires: pip install z3-solver)
python verify_z3_and_hilbert_gates.py
```

## License Boundary

Covered by the root repository [**LICENSE**](../LICENSE): non-commercial academic reproduction & internal evaluation only, with **NO PATENT LICENSE** granted (20 invention patent filings reserved by IPC Tech (Beijing) Co., Ltd.).
