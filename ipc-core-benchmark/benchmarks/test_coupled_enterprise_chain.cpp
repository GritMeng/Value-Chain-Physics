#include "ipc_core/sandbox_operators.h"
#include <cassert>
#include <cmath>
#include <iostream>

int main() {
  using namespace ipc_core;
  std::cout << "================================================================\n";
  std::cout << "  [Suite 8] Cross-Group Leg SWAP & Coupled Enterprise Chain\n";
  std::cout << "================================================================\n";

  // 1. Cross-Group Stranded-Leg Atomic SWAP (A1@G1 + B2@G2 -> 100 Pure G1 Sets)
  CrossGroupLegSwapInput sw_in{};
  auto sw = evaluate_cross_group_stranded_leg_swap(sw_in);
  assert(std::abs(sw.legacy_kitted_qty - 0.0) < 1e-6);
  assert(std::abs(sw.legacy_shortage_qty - 100.0) < 1e-6);
  assert(std::abs(sw.legacy_stranded_legs - 200.0) < 1e-6);
  assert(sw.swap_executed && std::abs(sw.swapped_leg_qty - 100.0) < 1e-6);
  assert(std::abs(sw.ipc_kitted_qty - 100.0) < 1e-6);
  assert(std::abs(sw.ipc_shortage_qty - 0.0) < 1e-6);
  assert(std::abs(sw.ipc_stranded_legs - 0.0) < 1e-6);
  assert(std::abs(sw.lbl_ceiling_excess - 0.0) < 1e-6);
  std::cout << "[PASS 8A] Cross-Group Stranded-Leg SWAP: Legacy Kitted=0 (Stranded=200) -> IPC Atomic 1-Hop SWAP=100 Sets (Stranded=0, LBL Excess=0)\n";

  // Atomic rollback guard when donor is incompatible + LBL ceiling clamping & pure-group conservation
  CrossGroupLegSwapInput sw_blk = sw_in;
  sw_blk.donor_compatible_b2 = false;
  sw_blk.lbl_po_ceiling = 40.0;
  sw_blk.free_a2_g2 = 60.0;
  auto sw_r = evaluate_cross_group_stranded_leg_swap(sw_blk);
  assert(!sw_r.swap_executed && std::abs(sw_r.swapped_leg_qty - 0.0) < 1e-6);
  assert(std::abs(sw_r.legacy_kitted_qty - 60.0) < 1e-6);
  assert(std::abs(sw_r.legacy_stranded_legs - 140.0) < 1e-6);
  assert(std::abs(sw_r.new_po_created - 40.0) < 1e-6);
  assert(std::abs(sw_r.ipc_shortage_qty - 0.0) < 1e-6);
  assert(std::abs(sw_r.lbl_ceiling_excess - 0.0) < 1e-6);

  // 2. Coupled Enterprise Chain: Soft Depletion vs Hard-Cut ECN + Shared Rig RCPSP + Weekly Cash Barrier + AI Red-Team
  CoupledEnterpriseInput cp_soft{};
  auto r_soft = evaluate_coupled_enterprise_chain(cp_soft);
  assert(std::abs(r_soft.g1_absorbed_qty - 100.0) < 1e-6);
  assert(std::abs(r_soft.ecn_total_bill_wan - 54.0) < 1e-6);
  assert(r_soft.rcpsp_beta_slip_days == 8);
  assert(!r_soft.cash_barrier_breached);
  assert(r_soft.requires_triad_blind_signoff);

  // Shock A: Immediate Hard-Cut ECN jumps total ECN bill from 54.0w -> 65.0w (+11.0w obsolete G1 scrap)
  CoupledEnterpriseInput cp_hard = cp_soft;
  cp_hard.ecn_immediate_hard_cut = true;
  auto r_hard = evaluate_coupled_enterprise_chain(cp_hard);
  assert(std::abs(r_hard.ecn_total_bill_wan - 65.0) < 1e-6);

  // Shock B: +600 Rush VIP Order + Tightened Cash Barrier -> Breaches Group Weekly Cash Absorbing Barrier & Blocks AI Fake Supply
  CoupledEnterpriseInput cp_shock = cp_soft;
  cp_shock.rush_order_qty = 600.0;
  cp_shock.min_cash_barrier_wan = 750.0;
  cp_shock.ai_attempt_fake_supply_qty = 500.0;
  auto r_shock = evaluate_coupled_enterprise_chain(cp_shock);
  assert(r_shock.cash_barrier_breached);
  assert(r_shock.ai_redteam_blocked);
  assert(r_shock.requires_triad_blind_signoff);
  std::cout << "[PASS 8B] Coupled One-Plan Chain: Soft ECN=54.0w -> Hard ECN=65.0w | Shared-Rig RCPSP Slip="
            << r_soft.rcpsp_beta_slip_days << "d | Cash Barrier & AI Red-Team Guard Verified\n";

  return 0;
}

