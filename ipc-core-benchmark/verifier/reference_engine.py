"""
IPC Core Independent Reference Engine (Python 独立数学审计参照实现)
用于与 C++17 开源微内核逐项双发交叉对账（零第三方库依赖）。
"""

import math
from typing import List, Dict, Tuple


def evaluate_sequencing_coupling_python(
    d1_req=4, d2_req=2, m1_avail=4, m2_oh=1, m2_po=3, m3_avail=2
) -> Dict[str, int]:
    trad_d1_m2 = min(m2_oh, m2_po)
    trad_d2_m2 = max(m2_oh, m2_po)
    trad_d1_fin = max(m1_avail, trad_d1_m2)
    trad_d2_fin = max(m3_avail, trad_d2_m2)

    d1_earliest = max(m1_avail, trad_d1_m2)
    d2_earliest = max(m3_avail, trad_d1_m2)
    if d2_earliest < d1_earliest and trad_d2_m2 <= d1_earliest:
        ipc_d2_fin = max(m3_avail, trad_d1_m2)
        ipc_d1_fin = max(m1_avail, trad_d2_m2)
        ipc_idle = max(0, ipc_d2_fin - trad_d1_m2)
    else:
        ipc_d1_fin, ipc_d2_fin = trad_d1_fin, trad_d2_fin
        ipc_idle = max(0, trad_d1_fin - trad_d1_m2)

    return {
        "trad_d1_finish": trad_d1_fin,
        "trad_d2_finish": trad_d2_fin,
        "trad_d2_delay": max(0, trad_d2_fin - d2_req),
        "trad_idle_lock": max(0, trad_d1_fin - trad_d1_m2),
        "ipc_d1_finish": ipc_d1_fin,
        "ipc_d2_finish": ipc_d2_fin,
        "ipc_d2_delay": max(0, ipc_d2_fin - d2_req),
        "ipc_idle_lock": ipc_idle,
    }


def evaluate_group_sub_python(
    g1_sunk=11000.0, g1_expedite=1000.0, g2_new=12000.0
) -> Dict[str, float]:
    trad_total = g2_new + g1_sunk
    if g1_expedite < g2_new:
        ipc_cash, ipc_scrap = g1_expedite, 0.0
        ipc_total = ipc_cash + g1_sunk  # CFO 严守口径：正常领用库内长板计入账面成本（呆滞报废为 0）
    else:
        ipc_cash, ipc_scrap = g2_new, g1_sunk
        ipc_total = ipc_cash + ipc_scrap
    return {
        "trad_total": trad_total,
        "ipc_cash": ipc_cash,
        "ipc_scrap": ipc_scrap,
        "ipc_total": ipc_total,
        "net_savings": trad_total - ipc_total,
    }


def evaluate_incomplete_sub_python(
    gross_demand=1000.0,
    main_kitted=500.0,
    sub_avail=500.0,
    max_sub_ratio=0.30,
    dim_op="GE",
    candidate_dim=5000.0,
    required_dim=4500.0,
) -> Dict:
    dim_passed = (
        (candidate_dim + 1e-9 >= required_dim)
        if dim_op == "GE"
        else (abs(candidate_dim - required_dim) <= 1e-9)
    )
    theta = max(0.0, min(1.0, max_sub_ratio))
    gap = max(0.0, gross_demand - main_kitted)
    cap_gross = math.floor(theta * gross_demand + 1e-9)
    legacy_used = min(gap, sub_avail, cap_gross) if (dim_passed and theta > 0) else 0.0
    legacy_out = main_kitted + legacy_used
    legacy_ratio = (legacy_used / legacy_out) if legacy_out > 0 else 0.0

    if not dim_passed or theta <= 0:
        ipc_used = 0.0
    else:
        cap_anchor = (
            math.floor((theta / (1.0 - theta)) * main_kitted + 1e-9)
            if theta < 1.0 - 1e-9
            else 1e18
        )
        ipc_used = min(gap, sub_avail, cap_gross, cap_anchor)
    ipc_out = main_kitted + ipc_used
    ipc_ratio = (ipc_used / ipc_out) if ipc_out > 0 else 0.0
    return {
        "dim_passed": dim_passed,
        "legacy_sub_used": legacy_used,
        "legacy_ratio": legacy_ratio,
        "legacy_breached": legacy_ratio > theta + 1e-9,
        "ipc_sub_used": ipc_used,
        "ipc_ratio": ipc_ratio,
        "ipc_within_cap": ipc_ratio <= theta + 1e-9,
    }


def allocate_class1_python(net_demand: float, group_items: List[Dict]) -> int:
    total_hist = sum(item["cum_dispatched_qty"] for item in group_items)
    current_total = total_hist + net_demand
    best_alt = None
    max_gap = -1.0
    for item in group_items:
        due_qty = current_total * item["target_ratio"]
        gap = abs(item["cum_dispatched_qty"] - due_qty)
        if gap > max_gap or (
            abs(gap - max_gap) < 1e-9
            and (best_alt is None or item["target_ratio"] > best_alt["target_ratio"])
        ):
            max_gap = gap
            best_alt = item
    return best_alt["child_id"] if best_alt else -1


def allocate_class3_renorm_python(
    net_demand: float, candidates: List[Dict]
) -> List[Tuple[int, float]]:
    active = [dict(c, current_ratio=c["target_ratio"]) for c in candidates]
    rem = net_demand
    out = []
    while rem > 0 and active:
        for c in active:
            c["due_qty"] = c["current_ratio"] * rem
        active.sort(key=lambda x: (-x["due_qty"], -x["target_ratio"]))
        chosen = active.pop(0)
        lot = chosen["lot_size"]
        actual = math.ceil(chosen["due_qty"] / lot) * lot
        take = min(actual, chosen["avail"], rem)
        out.append((chosen["child_id"], take))
        rem -= take
        if rem <= 0 or not active:
            break
        s_due = sum(c["due_qty"] for c in active)
        for c in active:
            c["current_ratio"] = c["due_qty"] / s_due if s_due > 0 else 1.0 / len(active)
    return out


def evaluate_codp_python(
    bare_mfg_lt=4, pack_lt=1, dtol=3, sla=1, countries=4, sigma=40.0, z=2.0,
    bare_cost=600.0, fg_cost=800.0, legacy_early_engraving=False
) -> Dict:
    chip_gate1 = (bare_mfg_lt + pack_lt) <= dtol
    bare_gate1 = pack_lt <= dtol
    bare_gate2 = bare_gate1 and (not legacy_early_engraving)

    tau_a = max(0, bare_mfg_lt + pack_lt - sla)
    plan_a_units = countries * (z * sigma * math.sqrt(tau_a))
    plan_a_cap = plan_a_units * fg_cost

    tau_b = max(0, bare_mfg_lt)
    pooled_sigma = math.sqrt(countries) * sigma
    plan_b_units = z * pooled_sigma * math.sqrt(tau_b)
    plan_b_cap = plan_b_units * bare_cost

    return {
        "chip_gate1": chip_gate1,
        "bare_gate1": bare_gate1,
        "bare_gate2": bare_gate2,
        "plan_a_units": plan_a_units,
        "plan_a_cap": plan_a_cap,
        "plan_b_units": plan_b_units,
        "plan_b_cap": plan_b_cap,
        "unit_red_pct": (plan_a_units - plan_b_units) / plan_a_units * 100.0,
        "cap_red_pct": (plan_a_cap - plan_b_cap) / plan_a_cap * 100.0,
        "phi_shadow_cap": max(0.0, plan_a_cap - plan_b_cap),
    }


def evaluate_push_pull_python(
    dem_a=600.0, dem_b=400.0, sup_cap=800.0, daily_caps=(140.0, 140.0, 140.0, 140.0, 140.0, 100.0)
) -> Dict:
    tot = dem_a + dem_b
    eff = min(tot, sup_cap)
    alloc_a = eff * (dem_a / tot)
    alloc_b = eff * (dem_b / tot)
    tot_c = sum(daily_caps)
    da = [alloc_a * (c / tot_c) for c in daily_caps]
    db = [alloc_b * (c / tot_c) for c in daily_caps]
    return {
        "alloc_a": alloc_a,
        "alloc_b": alloc_b,
        "roll_a": dem_a - alloc_a,
        "roll_b": dem_b - alloc_b,
        "daily_a": da,
        "daily_b": db,
    }


def route_pull_overflow_python(
    order_qty, bucket_qty, month_cum, month_cap, days_to_due, procure_lt
) -> Tuple[str, float, float]:
    ov = max(0.0, order_qty - bucket_qty)
    if ov <= 1e-9:
        return ("IN_BUCKET_SILENT_CONSUME", 0.0, 0.0)
    if month_cum <= month_cap + 1e-9:
        return ("MODE_A_CONSUME_NEXT_BUCKET_ONLY", ov, 0.0)
    if days_to_due >= procure_lt:
        return ("MODE_B_TRIGGER_MRP_DIRECT", 0.0, ov)
    return ("MODE_C_BORROW_W2_AND_MRP_BACKFILL", ov, ov)


def itp_iop_alignment_python(
    master_demands: List[Dict], execution_demands: List[Dict], buffer_factor: float = 1.1
) -> Dict:
    firewalls = {}
    for d in master_demands:
        key = (d["due_day"], d["part_id"] // 10, d["customer_group"], d["region"])
        firewalls.setdefault(key, {"total_quota": 0.0, "consumed_qty": 0.0})
        firewalls[key]["total_quota"] += d["qty"] * buffer_factor

    scheduled, blocked = 0, 0
    for d in sorted(execution_demands, key=lambda x: x["priority"]):
        key = (d["due_day"], d["part_id"] // 10, d["customer_group"], d["region"])
        fw = firewalls.get(key)
        if fw and (fw["total_quota"] - fw["consumed_qty"]) >= d["qty"]:
            fw["consumed_qty"] += d["qty"]
            scheduled += 1
        else:
            blocked += 1
    return {"scheduled_orders": scheduled, "blocked_orders": blocked, "total_orders": len(execution_demands)}


def evaluate_two_stage_iop_python(
    forecast_bare_qty: float = 1000.0,
    daily_wc_cap: float = 300.0,
    chip_oh_day1: float = 600.0,
    chip_po_day: int = 4,
    chip_po_qty: float = 400.0,
    post_pack_lt: int = 1,
    horizon_days: int = 8,
    pull_orders: List[Dict] = None,
) -> Dict:
    if pull_orders is None:
        pull_orders = [
            {"order_id": "ORD_EU_500", "req_due_day": 4, "req_qty": 500.0, "allotment_cap": 500.0, "priority": 1},
            {"order_id": "ORD_AF_400", "req_due_day": 4, "req_qty": 400.0, "allotment_cap": 400.0, "priority": 2},
            {"order_id": "ORD_LATAM_250", "req_due_day": 4, "req_qty": 250.0, "allotment_cap": 100.0, "priority": 3},
        ]
    rem_fc = forecast_bare_qty
    avail_chip = chip_oh_day1
    daily_built = []
    idle_days = 0
    for d in range(1, horizon_days + 1):
        if d == chip_po_day:
            avail_chip += chip_po_qty
        if rem_fc > 1e-9 and avail_chip <= 1e-9 and daily_wc_cap > 0:
            idle_days += 1
        b = min(rem_fc, daily_wc_cap, avail_chip)
        daily_built.append(b)
        avail_chip -= b
        rem_fc -= b

    pool_rem = list(daily_built)
    bare_cum_d4 = sum(daily_built[: max(0, 4 - post_pack_lt)])
    legacy_d4_total = sum(o["req_qty"] for o in pull_orders if max(1 + post_pack_lt, o["req_due_day"]) <= 4)
    legacy_broken = max(0.0, legacy_d4_total - bare_cum_d4)

    promises = []
    total_blocked = 0.0
    for o in sorted(pull_orders, key=lambda x: x["priority"]):
        adm = min(o["req_qty"], max(0.0, o["allotment_cap"]))
        blk = max(0.0, o["req_qty"] - adm)
        total_blocked += blk
        need = adm
        last_d = 1
        for d_idx in range(horizon_days):
            if need <= 1e-9:
                break
            if pool_rem[d_idx] > 1e-9:
                tk = min(need, pool_rem[d_idx])
                pool_rem[d_idx] -= tk
                need -= tk
                last_d = d_idx + 1
        if need > 1e-9:
            last_d = horizon_days + 1
        promises.append({
            "order_id": o["order_id"],
            "admitted_qty": adm,
            "blocked_qty": blk,
            "ipc_promised_day": max(o["req_due_day"], last_d + post_pack_lt),
        })

    return {
        "daily_bare_built": daily_built,
        "idle_wait_chip_days": idle_days,
        "legacy_broken_promise_qty": legacy_broken,
        "ipc_broken_promise_qty": 0.0,
        "total_quota_blocked_qty": total_blocked,
        "promises": promises,
    }


def evaluate_network_algebra_python(
    req_spec: float = 256.0, req_cert_mask: int = 0x01, leaf_op: str = "GE"
) -> Dict:
    nodes = {
        0: ("FG_PHONE_EU", 256.0, 0x01),
        1: ("FG_PHONE_AF", 128.0, 0x02),
        2: ("SEMI_MAINBOARD", 0.0, 0x03),
        3: ("SEMI_POWER_KIT", 0.0, 0x03),
        4: ("PMIC_CHIP_SHARED", 0.0, 0x03),
        5: ("DIE_512M", 512.0, 0x03),
        6: ("DIE_256M", 256.0, 0x01),
        7: ("DIE_128M", 128.0, 0x02),
    }
    edges = [
        (0, 2, 1.0, "PASS"),
        (0, 3, 1.0, "PASS"),
        (1, 2, 1.0, "PASS"),
        (1, 3, 1.0, "PASS"),
        (2, 4, 1.0, "PASS"),
        (3, 4, 2.0, "PASS"),
        (2, 5, 1.0, "GE"),
        (2, 6, 1.0, "GE"),
        (2, 7, 1.0, "GE"),
    ]
    adj = {}
    rev = {}
    for p, c, u, op in edges:
        adj.setdefault(p, []).append((c, u, op))
        rev.setdefault(c, []).append(p)

    # Preorder spans from root 0
    vis = set()
    spans = {}
    rank_counter = [0]

    def dfs_span(u: int) -> int:
        vis.add(u)
        rank_counter[0] += 1
        r0 = rank_counter[0]
        sz = 1
        for c, _, _ in adj.get(u, []):
            if c not in vis:
                sz += dfs_span(c)
        spans[u] = (r0, sz)
        return sz

    dfs_span(0)

    pruned = [0]
    path_rows = []
    distinct_flux = {}

    def dfs_exp(u: int, qty: float) -> None:
        path_rows.append((u, qty))
        distinct_flux[u] = distinct_flux.get(u, 0.0) + qty
        for c, usage, op in adj.get(u, []):
            eff_op = leaf_op if op != "PASS" else "PASS"
            spec_v, cert_m = nodes[c][1], nodes[c][2]
            spec_ok = True
            if eff_op == "GE":
                spec_ok = (spec_v + 1e-9) >= req_spec
            elif eff_op == "EQ":
                spec_ok = abs(spec_v - req_spec) <= 1e-9
            cert_ok = (cert_m & req_cert_mask) == req_cert_mask
            if not (spec_ok and cert_ok):
                pruned[0] += 1
                continue
            dfs_exp(c, qty * usage)

    dfs_exp(0, 100.0)

    # Reverse Where-Used from shared PMIC (node 4)
    q = [4]
    seen = {4}
    roots = []
    while q:
        cur = q.pop(0)
        parents = rev.get(cur, [])
        if cur != 4 and not parents:
            roots.append(cur)
        for p in parents:
            if p not in seen:
                seen.add(p)
                q.append(p)

    return {
        "root_span": spans[0],
        "pruned_edges": pruned[0],
        "pmic_path_count": sum(1 for u, _ in path_rows if u == 4),
        "pmic_distinct_qty": distinct_flux.get(4, 0.0),
        "where_used_roots": sorted(roots),
    }


def evaluate_itp_kitting_most_gating_python(
    forecast_a: float = 6000.0,
    dedicated_supply_a: float = 5000.0,
    strategic_floor_a: float = 2000.0,
    exec_order_a: float = 4500.0,
    forecast_d: float = 3000.0,
    dedicated_supply_d: float = 3000.0,
    strategic_floor_d: float = 0.0,
    exec_order_d: float = 2000.0,
    shared_chip_supply: float = 6000.0,
) -> Dict[str, float]:
    kitted_a = min(max(0.0, forecast_a), max(0.0, dedicated_supply_a))
    kitted_d = min(max(0.0, forecast_d), max(0.0, dedicated_supply_d))
    sh = max(0.0, shared_chip_supply)
    is_gating = (kitted_a + kitted_d) > sh + 1e-9

    if not is_gating:
        allot_a, allot_d = kitted_a, kitted_d
    else:
        lock_a = min(max(0.0, strategic_floor_a), kitted_a, sh)
        lock_d = min(max(0.0, strategic_floor_d), kitted_d, max(0.0, sh - lock_a))
        rem_sup = max(0.0, sh - lock_a - lock_d)
        flex_a = max(0.0, kitted_a - lock_a)
        flex_d = max(0.0, kitted_d - lock_d)
        flex_tot = flex_a + flex_d
        fair_a = rem_sup * (flex_a / flex_tot) if (flex_tot > 1e-9 and rem_sup > 0.0) else 0.0
        fair_d = (rem_sup - fair_a) if (flex_tot > 1e-9 and rem_sup > 0.0) else 0.0
        allot_a = lock_a + fair_a
        allot_d = lock_d + fair_d

    legacy_buy = max(0.0, forecast_a) + max(0.0, forecast_d)
    ipc_buy = allot_a + allot_d
    leg_take_a = min(max(0.0, exec_order_a), max(0.0, dedicated_supply_a), sh)
    leg_rem_sh = max(0.0, sh - leg_take_a)
    leg_ful_d = min(max(0.0, exec_order_d), max(0.0, dedicated_supply_d), leg_rem_sh)

    ipc_ful_a = min(max(0.0, exec_order_a), allot_a)
    ipc_ful_d = min(max(0.0, exec_order_d), allot_d)
    return {
        "kitted_a": kitted_a,
        "kitted_d": kitted_d,
        "is_most_gating": is_gating,
        "allotment_a": allot_a,
        "allotment_d": allot_d,
        "legacy_non_bottleneck_buy": legacy_buy,
        "ipc_renetted_buy": ipc_buy,
        "excess_buy_eliminated": max(0.0, legacy_buy - ipc_buy),
        "legacy_shortage_d": max(0.0, exec_order_d - leg_ful_d),
        "ipc_fulfilled_a": ipc_ful_a,
        "ipc_blocked_a": max(0.0, exec_order_a - ipc_ful_a),
        "ipc_fulfilled_d": ipc_ful_d,
        "ipc_shortage_d": max(0.0, exec_order_d - ipc_ful_d),
    }


def evaluate_multi_region_waterfilling_python(
    streams: List[Dict], shared_pools: List[Dict]
) -> Dict:
    kitted = [
        min([max(0.0, s["forecast_qty"])] + [max(0.0, c) for c in s.get("dedicated_caps", [])])
        for s in streams
    ]
    tot_kit = sum(kitted)
    min_ratio = 1e18
    gating_code = ""
    eff_cap = tot_kit
    for p in shared_pools:
        u = max(1e-9, p.get("unit_usage", 1.0))
        eq_sup = max(0.0, p["available_supply"]) / u
        ratio = (eq_sup / tot_kit) if tot_kit > 1e-9 else 1.0
        if ratio < min_ratio:
            min_ratio = ratio
            gating_code = p["part_code"]
            eff_cap = eq_sup

    has_bn = tot_kit > eff_cap + 1e-9
    n = len(streams)
    allot = [0.0] * n
    rank_idx = sorted(range(n), key=lambda i: streams[i]["strategic_rank"])

    if not has_bn:
        allot = list(kitted)
    else:
        rem = eff_cap
        for idx in rank_idx:
            fl = min(max(0.0, streams[idx].get("strategic_floor_qty", 0.0)), kitted[idx], rem)
            allot[idx] = fl
            rem = max(0.0, rem - fl)

        weights = [max(0.0, kitted[i] - allot[i]) for i in range(n)]
        active = [weights[i] > 1e-9 for i in range(n)]
        while rem > 1e-9:
            w_sum = sum(weights[i] for i in range(n) if active[i])
            if w_sum <= 1e-9:
                break
            capped = False
            dist = 0.0
            for i in range(n):
                if not active[i]:
                    continue
                room = kitted[i] - allot[i]
                sh = rem * (weights[i] / w_sum)
                if sh >= room - 1e-9:
                    allot[i] = kitted[i]
                    dist += room
                    active[i] = False
                    capped = True
            if capped:
                rem = max(0.0, rem - dist)
                continue
            for i in range(n):
                if active[i]:
                    allot[i] += rem * (weights[i] / w_sum)
            rem = 0.0

    leg_buy = sum(max(0.0, s["forecast_qty"]) * s.get("non_bottleneck_usage", 1.0) for s in streams)
    ipc_buy = sum(allot[i] * streams[i].get("non_bottleneck_usage", 1.0) for i in range(n))
    return {
        "has_bottleneck": has_bn,
        "most_gating_part_code": gating_code,
        "total_kitted_demand": tot_kit,
        "total_allotment": sum(allot),
        "allotments": allot,
        "excess_buy_eliminated": max(0.0, leg_buy - ipc_buy),
    }


def evaluate_cross_group_stranded_leg_swap_python(
    kit_order_qty: float = 100.0,
    flex_donor_qty: float = 100.0,
    free_a1_g1: float = 100.0,
    free_b1_g1: float = 0.0,
    free_a2_g2: float = 0.0,
    free_b2_g2: float = 100.0,
    lbl_po_ceiling: float = 0.0,
    donor_compatible_b2: bool = True,
) -> Dict:
    kit_qty = max(0.0, kit_order_qty)
    flex_qty = max(0.0, flex_donor_qty)
    a1 = max(0.0, free_a1_g1)
    b1 = max(0.0, free_b1_g1)
    a2 = max(0.0, free_a2_g2)
    b2 = max(0.0, free_b2_g2)
    lbl_cap = max(0.0, lbl_po_ceiling)

    direct_g1 = min(a1, b1)
    direct_g2 = min(a2, b2)
    pick_g1_direct = direct_g1 >= direct_g2
    used_g1 = min(kit_qty, direct_g1) if pick_g1_direct else 0.0
    used_g2 = 0.0 if pick_g1_direct else min(kit_qty, direct_g2)

    leg_kit = used_g1 + used_g2
    leg_short = max(0.0, kit_qty - leg_kit)
    leg_stranded = (a1 - used_g1) + (b1 - used_g1) + (a2 - used_g2) + (b2 - used_g2)

    direct_g1_all = min(kit_qty, direct_g1)
    need_g1 = max(0.0, kit_qty - direct_g1_all)
    can_swap = min(need_g1, a1 - direct_g1_all, b2, flex_qty) if donor_compatible_b2 else 0.0

    if need_g1 > 1e-9 and can_swap + 1e-9 >= need_g1:
        swap_exec = True
        swapped = need_g1
        ipc_kit = kit_qty
        ipc_stranded = (a1 - kit_qty) + (b1 - direct_g1_all) + a2 + (b2 - need_g1)
    else:
        swap_exec = False
        swapped = 0.0
        ipc_kit = leg_kit
        ipc_stranded = leg_stranded

    unmet_after_swap = max(0.0, kit_qty - ipc_kit)
    new_po = min(unmet_after_swap, lbl_cap)
    lbl_excess = max(0.0, new_po - lbl_cap)
    ipc_short = max(0.0, unmet_after_swap - new_po)

    return {
        "legacy_kitted_qty": leg_kit,
        "legacy_shortage_qty": leg_short,
        "legacy_stranded_legs": leg_stranded,
        "swap_executed": swap_exec,
        "swapped_leg_qty": swapped,
        "ipc_kitted_qty": ipc_kit,
        "ipc_shortage_qty": ipc_short,
        "ipc_stranded_legs": ipc_stranded,
        "new_po_created": new_po,
        "lbl_ceiling_excess": lbl_excess,
    }


def evaluate_coupled_enterprise_chain_python(
    base_demand_qty: float = 100.0,
    rush_order_qty: float = 0.0,
    g1_sunk_oh_qty: float = 100.0,
    g1_sunk_unit_cost: float = 1100.0,
    g1_short_leg_unit_cost: float = 100.0,
    g2_new_kit_unit_cost: float = 1200.0,
    ecn_immediate_hard_cut: bool = False,
    dedicated_mold_orig_wan: float = 60.0,
    mold_remaining_ratio: float = 0.50,
    retool_capex_wan: float = 18.0,
    ecn_test_rig_days: int = 4,
    eto_alpha_es: int = 6,
    eto_alpha_dur: int = 6,
    eto_beta_es: int = 8,
    beta_daily_penalty_wan: float = 1.5,
    opening_cash_wan: float = 620.0,
    bank_credit_wan: float = 300.0,
    weekly_fixed_opex_wan: float = 120.0,
    min_cash_barrier_wan: float = 250.0,
    ai_attempt_fake_supply_qty: float = 0.0,
) -> Dict:
    total_dem = max(0.0, base_demand_qty + rush_order_qty)
    g1_abs = min(total_dem, max(0.0, g1_sunk_oh_qty)) if (not ecn_immediate_hard_cut and g1_short_leg_unit_cost < g2_new_kit_unit_cost) else 0.0
    g2_buy = max(0.0, total_dem - g1_abs)
    unabs_g1 = max(0.0, g1_sunk_oh_qty - g1_abs)
    ecn_scrap_wan = ((unabs_g1 * g1_sunk_unit_cost) / 10000.0) if ecn_immediate_hard_cut else 0.0
    mold_wo_wan = max(0.0, dedicated_mold_orig_wan * mold_remaining_ratio)

    alpha_fin = eto_alpha_es + max(0, eto_alpha_dur)
    rig_free = alpha_fin + max(0, ecn_test_rig_days)
    beta_es_lvl = max(eto_beta_es, rig_free)
    beta_slip = max(0, beta_es_lvl - eto_beta_es)
    rig_pen_wan = float(max(0, ecn_test_rig_days)) * beta_daily_penalty_wan
    ecn_tot_wan = ecn_scrap_wan + mold_wo_wan + max(0.0, retool_capex_wan) + rig_pen_wan

    proc_out_wan = (g1_abs * g1_short_leg_unit_cost + g2_buy * g2_new_kit_unit_cost) / 10000.0
    tot_liq = max(0.0, opening_cash_wan) + max(0.0, bank_credit_wan)
    end_liq = tot_liq - (proc_out_wan + max(0.0, retool_capex_wan) + max(0.0, weekly_fixed_opex_wan))
    headroom = end_liq - min_cash_barrier_wan
    breached = headroom < -1e-9
    ai_blk = ai_attempt_fake_supply_qty > 1e-9
    req_triad = (ecn_tot_wan >= 50.0) or breached or ai_blk
    return {
        "g1_absorbed_qty": g1_abs,
        "g2_new_buy_qty": g2_buy,
        "procurement_cash_out_wan": proc_out_wan,
        "ecn_oh_scrap_wan": ecn_scrap_wan,
        "ecn_mold_writeoff_wan": mold_wo_wan,
        "ecn_rig_penalty_wan": rig_pen_wan,
        "ecn_total_bill_wan": ecn_tot_wan,
        "rcpsp_beta_leveled_es": beta_es_lvl,
        "rcpsp_beta_slip_days": beta_slip,
        "ending_liquidity_wan": end_liq,
        "cash_headroom_wan": headroom,
        "cash_barrier_breached": breached,
        "ai_redteam_blocked": ai_blk,
        "requires_triad_blind_signoff": req_triad,
    }


def evaluate_capacity_leftshift_and_sr_5gate_python(
    daily_cap: float = 100.0,
    flex_o1_qty: float = 100.0,
    urgent_o2_qty: float = 100.0,
    setup_hours_saved: float = 2.5,
    overdue_zombie_po_qty: float = 80.0,
    supplier_confirmed_pullin: bool = False,
) -> Dict:
    leg_d5_load = max(0.0, flex_o1_qty) + max(0.0, urgent_o2_qty)
    leg_overload = max(0.0, leg_d5_load - daily_cap)
    ipc_shift_d3 = min(max(0.0, flex_o1_qty), max(0.0, daily_cap))
    rem_o1_d5 = max(0.0, flex_o1_qty - ipc_shift_d3)
    ipc_d5_load = rem_o1_d5 + min(max(0.0, urgent_o2_qty), max(0.0, daily_cap - rem_o1_d5))
    ipc_delayed = max(0.0, leg_d5_load - (ipc_shift_d3 + ipc_d5_load))
    return {
        "legacy_d5_overload": leg_overload,
        "ipc_d3_shifted_qty": ipc_shift_d3,
        "ipc_d5_load": ipc_d5_load,
        "ipc_delayed_qty": ipc_delayed,
        "setup_hours_saved": max(0.0, setup_hours_saved),
        "stripped_zombie_po_qty": max(0.0, overdue_zombie_po_qty),
        "promised_day": 5 if supplier_confirmed_pullin else 8,
    }


def evaluate_fifo_rolling_cost_forecast_python(
    weekly_qty: float = 250.0,
    sell_price: float = 1000.0,
    oh_qty: float = 400.0,
    oh_cost: float = 700.0,
    sr_qty: float = 300.0,
    sr_cost: float = 750.0,
    fwd_cost: float = 830.0,
    margin_floor_pct: float = 22.0,
    weeks: int = 6,
) -> Dict:
    cum = 0.0
    unit_costs = []
    gm_pcts = []
    first_breach_week = -1
    tot_consumed = 0.0
    for w in range(1, weeks + 1):
        c0, c1 = cum, cum + weekly_qty
        q_oh = max(0.0, min(c1, oh_qty) - min(c0, oh_qty))
        q_sr = max(0.0, min(c1, oh_qty + sr_qty) - max(c0, oh_qty))
        q_fw = max(0.0, weekly_qty - q_oh - q_sr)
        cum = c1
        tot_consumed += (q_oh + q_sr + q_fw)
        uc = (q_oh * oh_cost + q_sr * sr_cost + q_fw * fwd_cost) / max(1e-9, weekly_qty)
        gm = ((sell_price - uc) / max(1e-9, sell_price)) * 100.0
        unit_costs.append(round(uc, 4))
        gm_pcts.append(round(gm, 2))
        if gm + 1e-9 < margin_floor_pct and first_breach_week < 0:
            first_breach_week = w
    return {
        "weekly_unit_costs": unit_costs,
        "weekly_gm_pcts": gm_pcts,
        "first_breach_week": first_breach_week,
        "conservation_diff": abs(tot_consumed - weekly_qty * weeks),
    }
