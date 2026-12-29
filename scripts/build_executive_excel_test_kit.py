# -*- coding: utf-8 -*-
"""
生成公网 GitHub 免安装企业验真附件：
  demo/IPC_十行数据早会验真试金题_带公式版.xlsx

特点：
  1. 100% 原生 Excel 公式（=MIN / =MAX / =IF / =SUM / =INT / =CEILING），零宏（.xlsx）、零外部链接；
  2. 同时写入每个公式单元格的精确预计算缓存值（微信手机预览 / WPS / Mac QuickLook 打开即见完整数字，桌面 Excel 改浅黄底格子即刻实时重算）；
  3. 严守洁净室公开无菌最小模型边界，不暴露任何商业整机 260 张物理表结构或私有源码。
"""

from __future__ import annotations

from pathlib import Path
import xlsxwriter

REPO_ROOT = Path(__file__).resolve().parent.parent
OUT_XLSX = REPO_ROOT / "demo" / "IPC_十行数据早会验真试金题_带公式版.xlsx"


def build_workbook() -> Path:
    OUT_XLSX.parent.mkdir(parents=True, exist_ok=True)
    wb = xlsxwriter.Workbook(str(OUT_XLSX))

    font_base = {"font_name": "微软雅黑", "font_size": 10, "valign": "vcenter", "text_wrap": True}
    fmt_title = wb.add_format({**font_base, "font_size": 14, "bold": True, "font_color": "#FFFFFF", "bg_color": "#132235", "align": "left"})
    fmt_sub = wb.add_format({**font_base, "font_color": "#334155", "bg_color": "#F8FAFC", "align": "left"})
    fmt_sec = wb.add_format({**font_base, "font_size": 11, "bold": True, "font_color": "#0F172A", "bg_color": "#E2E8F0", "border": 1, "border_color": "#CBD5E1"})
    fmt_th = wb.add_format({**font_base, "bold": True, "font_color": "#FFFFFF", "bg_color": "#2C3E50", "align": "center", "border": 1, "border_color": "#CBD5E1"})

    def mk(align="left", bold=False, bg=None, color="#0F172A", num_format=None):
        d = {**font_base, "align": align, "bold": bold, "font_color": color, "border": 1, "border_color": "#CBD5E1"}
        if bg:
            d["bg_color"] = bg
        if num_format:
            d["num_format"] = num_format
        return wb.add_format(d)

    f_txt_l = mk("left")
    f_txt_c = mk("center")
    f_bold_c = mk("center", bold=True)
    f_num = mk("right", num_format="#,##0")
    f_dec1 = mk("right", num_format="0.0")
    f_dec2 = mk("right", num_format="#,##0.00")
    f_pct1 = mk("right", num_format="0.0%")
    f_pct2 = mk("right", num_format="0.00%")

    f_in_int = mk("right", bold=True, bg="#FFF9E5", color="#9A3412", num_format="#,##0")
    f_in_day = mk("center", bold=True, bg="#FFF9E5", color="#9A3412", num_format="0")
    f_in_dec1 = mk("right", bold=True, bg="#FFF9E5", color="#9A3412", num_format="0.0")
    f_in_pct = mk("right", bold=True, bg="#FFF9E5", color="#9A3412", num_format="0.0%")

    f_bad_txt = mk("left", bold=True, bg="#FEF2F2", color="#B91C1C")
    f_bad_int = mk("right", bold=True, bg="#FEF2F2", color="#B91C1C", num_format="#,##0")
    f_bad_dec1 = mk("right", bold=True, bg="#FEF2F2", color="#B91C1C", num_format="0.0")
    f_bad_pct = mk("right", bold=True, bg="#FEF2F2", color="#B91C1C", num_format="0.0%")
    f_bad_pct2 = mk("right", bold=True, bg="#FEF2F2", color="#B91C1C", num_format="0.00%")

    f_good_txt = mk("left", bold=True, bg="#F0FDF4", color="#15803D")
    f_good_c = mk("center", bold=True, bg="#F0FDF4", color="#15803D")
    f_good_int = mk("right", bold=True, bg="#F0FDF4", color="#15803D", num_format="#,##0")
    f_good_dec1 = mk("right", bold=True, bg="#F0FDF4", color="#15803D", num_format="0.0")
    f_good_pct = mk("right", bold=True, bg="#F0FDF4", color="#15803D", num_format="0.0%")
    f_good_pct2 = mk("right", bold=True, bg="#F0FDF4", color="#15803D", num_format="0.00%")

    def banner(ws, ncols: int, title: str, sub: str) -> None:
        ws.merge_range(0, 0, 0, ncols - 1, title, fmt_title)
        ws.set_row(0, 30)
        ws.merge_range(1, 0, 1, ncols - 1, sub, fmt_sub)
        ws.set_row(1, 24)

    def section(ws, r: int, ncols: int, text: str) -> None:
        ws.merge_range(r, 0, r, ncols - 1, text, fmt_sec)
        ws.set_row(r, 22)

    def thead(ws, r: int, cols: list[str]) -> None:
        ws.set_row(r, 24)
        for c_i, h in enumerate(cols):
            ws.write(r, c_i, h, fmt_th)

    def widths(ws, wlist: list[int]) -> None:
        for i, w in enumerate(wlist):
            ws.set_column(i, i, w)

    # =========================================================================
    # Sheet 0: 早会怎么考现有系统
    # =========================================================================
    ws0 = wb.add_worksheet("00_早会怎么考现有系统")
    banner(
        ws0, 5,
        "IPC 全链路 One Plan · 企业早会“十行数据验真试金题”（带原生公式可改数版）",
        "不用看几百页方案 PPT，直接拿这 5 道不到十行数据的真实小账，去考您现有的 ERP/APS 系统或软件厂商（浅黄底色格子均可随便改数实时重算）。"
    )
    section(ws0, 3, 5, "一、5 道早会试金题一览（与公网 V01–V14 实机演示视频及免安装网页沙盘一一对应）")
    thead(ws0, 4, ["试金题工作表", "对应视频", "考的是哪个日常真问题", "现有 MRP / APS 常见算错结果", "IPC 正确结果（本表公式实时可验）"])
    guide_rows = [
        ("题1_200套通用件抢料", "V01", "预测 100% 准、库存一分不差，两笔订单共用同一颗通用件时怎么分料？",
         "按客户级别先把现货锁给要等第 4 天专用件的晚单，硬把第 2 天急单拖成违约（准交率 50%）",
         "先算谁哪天能配齐再分料：现货给第 2 天急单、第 3 天在途给第 4 天晚单，不多买一颗料 100% 按时交货"),
        ("题2_110万老库存盘活", "V03", "库房躺着 110 万老主芯片，只缺 10 万配角小料，换新套组要 120 万，系统怎么选？",
         "把早花出去的老库存重算一遍成本（110+10=120万），误判新套组划算，老芯片全变呆滞，多掏 110 万现金",
         "已入库老料沉没成本记 0，只比还要新掏多少现金：花 10 万买小料直接救活 110 万老芯片，净省 110 万"),
        ("题3_副料30%上限与凑套", "V04", "主料临时缺货时，副料最多掺 30% 的品质红线守不守得住？零散余料能不能跨单凑整套？",
         "主料只够 500 套时照派 300 颗副料，副料占比冲到 37.5% 越过品质红线；两张单各抱半套余料判 0 套齐套",
         "按主料实到量严格卡住 214 颗（29.97%）不越线；借兼容订单一步对调余料，当场凑出 100 套纯组整机"),
        ("题4_三大区锁额度与凑整", "V02 / V06", "紧缺料怎么防一个大区首日抢空？三家供方按比例分单又要凑整盘（300颗/盘）怎么防多买？",
         "滑窗预测冲减造成月末虚增需求，共池先到先抢；三家各自向上凑整盘，1,000 颗需求买回 1,200 颗呆滞",
         "各销售区独立锁额度、到期未用完备池自动释放；每凑满一家整盘动态重算剩余比例，买回正好 1,000 颗"),
        ("题5_改图四笔账与滚动成本", "V09 / V10", "研发签字改图纸前要算哪几笔钱？原材料涨跌价隔几周真正穿透到成品毛利底线？",
         "只看新旧 BOM 差几块钱，漏掉老料报废、旧模摊销与抢台架延期罚金；全年只按静态标准成本算毛利",
         "签字前一次算清改图四笔总账（软切 54 万 vs 硬切 65 万）；按老料->在途->新购消化顺序逐周算出真实毛利预警"),
    ]
    for idx, r in enumerate(guide_rows, 5):
        ws0.set_row(idx, 38)
        ws0.write(idx, 0, r[0], f_bold_c)
        ws0.write(idx, 1, r[1], f_txt_c)
        ws0.write(idx, 2, r[2], f_txt_l)
        ws0.write(idx, 3, r[3], f_bad_txt)
        ws0.write(idx, 4, r[4], f_good_txt)

    section(ws0, 11, 5, "二、怎么在明天早会上用这张表？（三步验真法）")
    tips = [
        ("第 1 步：改黄格子", "翻到后面任意一页工作表，凡是浅黄底色的数字（订单量、库存、交期、单价、掺用上限），都可以直接改成您自己工厂的真实数字。"),
        ("第 2 步：看公式对比", "红底列（传统孤立算法）和绿底列（IPC 全链路算法）全部采用纯透明 Excel 公式实时算出，末尾自带“守恒核对差值 = 0”自动校验行。"),
        ("第 3 步：考现有系统", "把同一组不到 10 行的基础数据录入贵司现有测试环境（或发给软件厂商现场跑），只问一句：不用人手工改单子，系统自己算出来的是红列还是绿列？"),
    ]
    for idx, (k, v) in enumerate(tips, 12):
        ws0.set_row(idx, 26)
        ws0.write(idx, 0, k, f_bold_c)
        ws0.merge_range(idx, 1, idx, 4, v, f_txt_l)
    widths(ws0, [24, 13, 34, 38, 40])
    ws0.freeze_panes(5, 0)

    # =========================================================================
    # Sheet 1: 题1_200套通用件抢料 (V01)
    # =========================================================================
    ws1 = wb.add_worksheet("题1_200套通用件抢料")
    banner(ws1, 6, "试金题 1（对应 V01）：200 套通用件 5 秒反例 —— 别按客户级别抢现货，谁先配齐先给谁",
           "测试前提：预测 100% 准确、库存账实一致。改浅黄底数字即可重算，看系统会不会把现货锁给还缺专用件的晚单。")
    section(ws1, 3, 6, "一、输入业务底数（浅黄底可改）")
    thead(ws1, 4, ["单据/物料对象", "角色说明", "数量 (套)", "需求交期 / 到货日 (第几天)", "优先级权重", "备注"])
    s1_inputs = [
        ("需求 1（优先级高）", "需 1 套专用件 M1 + 1 套通用件 M2", 200, 4, "10", "第 4 天交货的大客户单"),
        ("需求 2（优先级普通）", "需 1 套专用件 M3 + 1 套通用件 M2", 200, 2, "1", "第 2 天就要交货的常规急单"),
        ("通用件 M2（第 1 批现货）", "两笔需求都能用", 200, 0, "-", "当前库房现货（第 0 天可用）"),
        ("通用件 M2（第 2 批在途）", "两笔需求都能用", 200, 3, "-", "在途确定第 3 天到货"),
        ("需求 1 专用件 M1（在途）", "仅需求 1 可用", 200, 4, "-", "第 4 天才到货（决定需求 1 最早第 4 天配齐）"),
        ("需求 2 专用件 M3（现货）", "仅需求 2 可用", 200, 0, "-", "库房已有现货（需求 2 拿到通用件就能开工）"),
    ]
    for off, r in enumerate(s1_inputs):
        rn = 5 + off  # Excel row 6..11
        ws1.set_row(rn, 21)
        ws1.write(rn, 0, r[0], f_txt_l)
        ws1.write(rn, 1, r[1], f_txt_l)
        ws1.write_number(rn, 2, r[2], f_in_int)
        ws1.write_number(rn, 3, r[3], f_in_day)
        ws1.write(rn, 4, r[4], f_txt_c)
        ws1.write(rn, 5, r[5], f_txt_l)

    section(ws1, 12, 6, "二、分步配料与交期结果对比（原生 Excel 公式自动计算）")
    thead(ws1, 13, ["核算指标", "传统按优先级抢现货算法", "IPC 先算齐套日再配料算法", "两者差值 / 改善", "计算公式说明", "校验状态"])
    # Excel rows 15..21 (0-based 14..20)
    s1_formulas = [
        ("需求 1 最早可齐套日 (天)", ("=D10", 4, f_num), ("=MAX(D10,D8)", 4, f_good_int), ("=C15-B15", 0, f_num), "受专用件 M1 到货日限制", ("客观边界", f_txt_c)),
        ("需求 1 抢走第 0 天通用件现货 (套)", ("=MIN(C6,C8)", 200, f_bad_int), ("=MAX(0,C6-C9)", 0, f_good_int), ("=C16-B16", -200, f_good_int), "传统先锁现货；IPC 晚绑第 3 天在途腾出现货", ("少占 200 套现货", f_good_c)),
        ("需求 2 第 2 天能拿到的通用件现货 (套)", ("=MAX(0,C8-B16)", 0, f_bad_int), ("=MIN(C7,C8-C16)", 200, f_good_int), ("=C17-B17", 200, f_good_int), "库房现货减去被需求 1 占走的数量", ("急单按时配齐", f_good_c)),
        ("需求 1 实际完工交货日 (天)", ("=MAX(D10,D8)", 4, f_num), ("=MAX(D10,IF(C9>=C6,D9,D8))", 4, f_good_int), ("=C18-B18", 0, f_num), "第 3 天在途早于第 4 天专用件，丝毫不耽误需求 1", ("按时交货 (D4)", f_good_c)),
        ("需求 2 实际完工交货日 (天)", ("=IF(B17>=C7,MAX(D11,D8),MAX(D11,D9))", 3, f_bad_int), ("=IF(C17>=C7,MAX(D11,D8),MAX(D11,D9))", 0, f_good_int), ("=B19-C19", 3, f_good_int), "传统被迫等第 3 天在途违约；IPC 第 0 天齐套准交", ("消除无故延期", f_good_c)),
        ("按时交货订单比例 (%)", ("=(IF(B18<=D6,1,0)+IF(B19<=D7,1,0))/2", 0.5, f_bad_pct), ("=(IF(C18<=D6,1,0)+IF(C19<=D7,1,0))/2", 1.0, f_good_pct), ("=C20-B20", 0.5, f_good_pct), "两笔需求均不晚于各自交期即为 100%", ("50% -> 100%", f_good_c)),
        ("通用件供需守恒核对残差 (套)", ("=(C8+C9)-(B16+B17+MIN(C9,C7-B17))", 0, f_num), ("=(C8+C9)-(C16+C17+MIN(C9,C6-C16))", 0, f_good_int), ("=C21-B21", 0, f_num), "总供给 (400) - 总分配 (400) 恒等于 0", ("=IF(C21=0,\"PASS (守恒=0)\",\"CHECK\")", "PASS (守恒=0)", f_good_c)),
    ]
    for off, row in enumerate(s1_formulas):
        rn = 14 + off
        ws1.set_row(rn, 22)
        ws1.write(rn, 0, row[0], f_txt_l)
        ws1.write_formula(rn, 1, row[1][0], row[1][2], row[1][1])
        ws1.write_formula(rn, 2, row[2][0], row[2][2], row[2][1])
        ws1.write_formula(rn, 3, row[3][0], row[3][2], row[3][1])
        ws1.write(rn, 4, row[4], f_txt_l)
        if len(row[5]) == 3:
            ws1.write_formula(rn, 5, row[5][0], row[5][2], row[5][1])
        else:
            ws1.write(rn, 5, row[5][0], row[5][1])
    widths(ws1, [28, 26, 26, 18, 38, 18])
    ws1.freeze_panes(5, 0)

    # =========================================================================
    # Sheet 2: 题2_110万老库存盘活 (V03)
    # =========================================================================
    ws2 = wb.add_worksheet("题2_110万老库存盘活")
    banner(ws2, 6, "试金题 2（对应 V03）：成套替代沉没成本盘活 —— 别把库房老库存重算成新掏的钱",
           "100 套订单，旧套片 G1 库里已有单价 11,000 元的主芯片 100 颗（钱早花出去了），只缺 1,000 元小料；新套片 G2 整套买 12,000 元。")
    section(ws2, 3, 6, "一、输入成套替代底数（浅黄底可改）")
    thead(ws2, 4, ["参数项", "数值", "单位", "业务说明", "所属套片组", "成本性质"])
    s2_in = [
        ("成品订单需求量", 100, f_in_int, "套", "当期客户订单需要出货套数", "共用需求", "刚性出货需求"),
        ("旧组 G1 主芯片在库现货", 100, f_in_int, "颗", "库房里现成躺着的老主芯片", "旧套片组 G1", "历史已付沉没成本"),
        ("旧组 G1 主芯片历史采购单价", 11000, f_in_int, "元/颗", "以前买进库房时的账面单价", "旧套片组 G1", "不再发生新现金流出"),
        ("旧组 G1 配套短板小料单价", 1000, f_in_int, "元/颗", "库房缺货、需要新掏钱补买的配角小料", "旧套片组 G1", "真实新增采购现金"),
        ("新组 G2 整套新购总单价", 12000, f_in_int, "元/套", "主芯片 G2 + 配料 G2 整套重新外购价", "新套片组 G2", "真实新增采购现金"),
        ("呆滞老库存期末跌价计提比例", 1.0, f_in_pct, "比例", "若弃用旧组 G1，老主芯片面临的报废跌价比例", "财务准则", "影响当期利润表"),
    ]
    for off, r in enumerate(s2_in):
        rn = 5 + off  # Excel row 6..11
        ws2.set_row(rn, 21)
        ws2.write(rn, 0, r[0], f_txt_l)
        ws2.write_number(rn, 1, r[1], r[2])
        ws2.write(rn, 2, r[3], f_txt_c)
        ws2.write(rn, 3, r[4], f_txt_l)
        ws2.write(rn, 4, r[5], f_txt_c)
        ws2.write(rn, 5, r[6], f_txt_c)

    section(ws2, 12, 6, "二、采购现金流出与公司真实总代价对比（原生 Excel 公式）")
    thead(ws2, 13, ["财务与计划指标", "传统按账面标准总成本选组 (误选G2)", "IPC 按新增采购现金选组 (盘活G1)", "IPC 净省金额 (元)", "逻辑说明", "校验状态"])
    # Excel rows 15..19
    ws2.set_row(14, 22)
    ws2.write(14, 0, "选用的套片方案", f_txt_l)
    ws2.write(14, 1, "弃用 G1，整套新买 G2", f_bad_txt)
    ws2.write_formula(14, 2, "=IF(B9<B10,\"盘活旧组 G1（仅补买短板小料）\",\"新买 G2\")", f_good_txt, "盘活旧组 G1（仅补买短板小料）")
    ws2.write(14, 3, "-", f_txt_c)
    ws2.write(14, 4, "比较补短板新掏现金 vs 买新组全套现金", f_txt_l)
    ws2.write(14, 5, "自动择优", f_good_c)

    s2_f = [
        ("本次还要新掏的采购现金 (元)", ("=B6*B10", 1200000), ("=MIN(B6,B7)*B9+MAX(0,B6-B7)*B10", 100000), ("=B16-C16", 1100000), "买 G2 要掏 120 万；补 G1 短板只掏 10 万", ("少掏 110 万现金", None)),
        ("库房老主芯片期末沦为呆滞报废 (元)", ("=B7*B8*B11", 1100000), ("=MAX(0,B7-B6)*B8*B11", 0), ("=B17-C17", 1100000), "弃用 G1 会把 110 万老芯片憋在库房计提减值", ("老库存呆滞清零", None)),
        ("公司前后合计付出的真实总成本 (元)", ("=B7*B8+B16", 2300000), ("=B7*B8+C16", 1200000), ("=B18-C18", 1100000), "历史已付老料(110万) + 本次新掏现金(120万 vs 10万)", ("230万 -> 120万", None)),
        ("成套齐套交付守恒校验差值 (套)", ("=B6-B6", 0), ("=B6-(MIN(B6,B7)+MAX(0,B6-B7))", 0), ("=C19-B19", 0), "旧组盘活套数 + 新组补齐套数 == 订单需求", ("=IF(C19=0,\"PASS (守恒=0)\",\"CHECK\")", "PASS (守恒=0)")),
    ]
    for off, row in enumerate(s2_f):
        rn = 15 + off
        ws2.set_row(rn, 22)
        ws2.write(rn, 0, row[0], f_txt_l)
        ws2.write_formula(rn, 1, row[1][0], f_bad_int if off < 3 else f_num, row[1][1])
        ws2.write_formula(rn, 2, row[2][0], f_good_int, row[2][1])
        ws2.write_formula(rn, 3, row[3][0], f_good_int if off < 3 else f_num, row[3][1])
        ws2.write(rn, 4, row[4], f_txt_l)
        if row[5][1] is not None:
            ws2.write_formula(rn, 5, row[5][0], f_good_c, row[5][1])
        else:
            ws2.write(rn, 5, row[5][0], f_good_c)
    widths(ws2, [28, 28, 28, 20, 38, 18])
    ws2.freeze_panes(5, 0)

    # =========================================================================
    # Sheet 3: 题3_副料30%上限与凑套 (V04)
    # =========================================================================
    ws3 = wb.add_worksheet("题3_副料30%上限与凑套")
    banner(ws3, 6, "试金题 3（对应 V04）：替代料 30% 掺用上限防越线 & 跨订单余料对调凑纯组",
           "上半题测主料断货时副料会不会超 30% 品质红线；下半题测两笔订单各抱半套余料时能不能不混装凑出 100 套整机。")
    section(ws3, 3, 6, "一、上半题：不完全替代 30% 掺用红线（浅黄底可改）")
    thead(ws3, 4, ["输入与核算项", "传统算法 / 输入值", "IPC 锚定主料算法", "单位", "公式与品质规则说明", "合规判定"])
    # Excel rows 6..11 (0-based 5..10)
    s3_top = [
        ("工单总需求量", 1000, f_in_int, ("=B6", 1000, f_num), "颗", "原计划总需求", "输入项"),
        ("主料当期实际可用现货", 500, f_in_int, ("=B7", 500, f_num), "颗", "主料临时少到货，实际只够 500 颗", "输入项"),
        ("副料库房可用现货", 500, f_in_int, ("=B8", 500, f_num), "颗", "库房里有充足副料", "输入项"),
        ("质量规定副料最高掺用比例", 0.30, f_in_pct, ("=B9", 0.30, f_pct1), "上限", "副料占本批实际总投料不得超过 30%", "质量硬红线"),
    ]
    for off, r in enumerate(s3_top):
        rn = 5 + off
        ws3.set_row(rn, 21)
        ws3.write(rn, 0, r[0], f_txt_l)
        ws3.write_number(rn, 1, r[1], r[2])
        ws3.write_formula(rn, 2, r[3][0], r[3][2], r[3][1])
        ws3.write(rn, 3, r[4], f_txt_c)
        ws3.write(rn, 4, r[5], f_txt_l)
        ws3.write(rn, 5, r[6], f_txt_c)

    ws3.set_row(9, 22)
    ws3.write(9, 0, "系统实际派发副料数量", f_txt_l)
    ws3.write_formula(9, 1, "=MIN(B8,B6*B9)", f_bad_int, 300)
    ws3.write_formula(9, 2, "=MIN(C8,INT(C7*C9/(1-C9)))", f_good_int, 214)
    ws3.write(9, 3, "颗", f_txt_c)
    ws3.write(9, 4, "传统按毛需求 1000×30%=300 误派；IPC 按主料 500×(0.3/0.7)=214 截断", f_txt_l)
    ws3.write(9, 5, "关键分水岭", f_good_c)

    ws3.set_row(10, 22)
    ws3.write(10, 0, "本批实际副料占比", f_txt_l)
    ws3.write_formula(10, 1, "=B10/(B7+B10)", f_bad_pct2, 300 / 800)
    ws3.write_formula(10, 2, "=C10/(C7+C10)", f_good_pct2, 214 / 714)
    ws3.write(10, 3, "实际占比", f_txt_c)
    ws3.write(10, 4, "传统飙到 37.50% 品质违约；IPC 严控在 29.97% 红线以内", f_txt_l)
    ws3.write_formula(10, 5, "=IF(C11<=C9+0.0001,\"PASS (未越红线)\",\"BREACH\")", f_good_c, "PASS (未越红线)")

    section(ws3, 12, 6, "二、下半题：禁止混装下的跨订单余料一步对调凑整套（浅黄底可改）")
    thead(ws3, 13, ["输入与核算项", "传统逐单死锁 / 输入", "IPC 一步换腿凑纯组", "单位", "现场物理动作说明", "守恒校验"])
    # Excel rows 15..18 (0-based 14..17)
    s3_bot = [
        ("严禁混装订单需求量", 100, "套", "要求整单必须纯用 G1 组(A1+B1)或纯用 G2 组(A2+B2)"),
        ("库房自由余料 A1（属 G1 组）", 100, "颗", "缺 B1，单靠自己配不成套"),
        ("库房自由余料 B2（属 G2 组）", 100, "颗", "缺 A2，跟 A1 又禁止同单混装"),
        ("旁边兼容订单已锁定的 B1", 100, "颗", "该兼容订单工艺上允许把 B1 等量换成 B2"),
    ]
    for off, r in enumerate(s3_bot):
        rn = 14 + off
        ws3.set_row(rn, 21)
        ws3.write(rn, 0, r[0], f_txt_l)
        ws3.write_number(rn, 1, r[1], f_in_int)
        ws3.write_formula(rn, 2, f"=B{rn+1}", f_num, r[1])
        ws3.write(rn, 3, r[2], f_txt_c)
        ws3.write(rn, 4, r[3], f_txt_l)
        ws3.write(rn, 5, "输入项", f_txt_c)

    ws3.set_row(18, 22)
    ws3.write(18, 0, "严禁混装订单最终齐套出货量", f_txt_l)
    ws3.write_number(18, 1, 0, f_bad_int)
    ws3.write_formula(18, 2, "=MIN(C15,C16,C17,C18)", f_good_int, 100)
    ws3.write(18, 3, "套", f_txt_c)
    ws3.write(18, 4, "IPC 用自由 B2 换出兼容单的 B1，跟自由 A1 凑成 100 套纯 G1", f_txt_l)
    ws3.write(18, 5, "0套 -> 100套", f_good_c)

    ws3.set_row(19, 22)
    ws3.write(19, 0, "库房剩余散件尾料（呆滞）", f_txt_l)
    ws3.write_formula(19, 1, "=B16+B17", f_bad_int, 200)
    ws3.write_formula(19, 2, "=C16+C17-2*C19", f_good_int, 0)
    ws3.write(19, 3, "颗", f_txt_c)
    ws3.write(19, 4, "兼容单交期不受损，库房两堆半套余料全部清空发走", f_txt_l)
    ws3.write_formula(19, 5, "=IF((C16+C17+C18)-(2*C19+C18)=0,\"PASS (守恒=0)\",\"CHECK\")", f_good_c, "PASS (守恒=0)")
    widths(ws3, [28, 22, 22, 13, 44, 18])
    ws3.freeze_panes(5, 0)

    # =========================================================================
    # Sheet 4: 题4_三大区锁额度与凑整 (V02 / V06)
    # =========================================================================
    ws4 = wb.add_worksheet("题4_三大区锁额度与凑整")
    banner(ws4, 6, "试金题 4（对应 V02 / V06）：三大区紧缺料额度隔离释放 & 多供应商整盘凑整零超买",
           "上半题看三大区怎么防抢货又不浪费备池余料；下半题看 1,000 颗需求按 50%:30%:20% 和 300 颗/盘分单怎么做到一颗不多买。")
    section(ws4, 3, 6, "一、三大销售区紧缺芯片额度隔离与截单日备池释放（浅黄底可改）")
    thead(ws4, 4, ["销售大区 / 备池", "核定保护额度 (颗)", "当期实际订单 (颗)", "额度内直接满足 (颗)", "超额度拦截待补 (颗)", "截单日备池救急后实发 (颗)"])
    # Excel rows 6..10 (0-based 5..9)
    reg_data = [
        ("北美大区 (高毛利主力)", 3525, 4500, 3525, 975, "=D6+MIN(E6,B9)", 3925),
        ("拉美大区", 2100, 2800, 2100, 700, "=D7", 2100),
        ("欧洲大区", 375, 1200, 375, 825, "=D8", 375),
    ]
    for off, r in enumerate(reg_data):
        rn = 5 + off
        row_1 = rn + 1
        ws4.set_row(rn, 21)
        ws4.write(rn, 0, r[0], f_txt_l)
        ws4.write_number(rn, 1, r[1], f_in_int)
        ws4.write_number(rn, 2, r[2], f_in_int)
        ws4.write_formula(rn, 3, f"=MIN(B{row_1},C{row_1})", f_num, r[3])
        ws4.write_formula(rn, 4, f"=MAX(0,C{row_1}-B{row_1})", f_num, r[4])
        ws4.write_formula(rn, 5, r[5], f_good_int if off == 0 else f_num, r[6])

    ws4.set_row(8, 21)
    ws4.write(8, 0, "总部战略备池 (截单日释放)", f_txt_l)
    ws4.write_number(8, 1, 400, f_in_int)
    ws4.write_number(8, 2, 0, f_num)
    ws4.write_number(8, 3, 0, f_num)
    ws4.write_number(8, 4, 0, f_num)
    ws4.write_formula(8, 5, "=MAX(0,B9-MIN(E6,B9))", f_good_int, 0)

    ws4.set_row(9, 22)
    ws4.write(9, 0, "全网合计与额度守恒核对 (PASS=6,400)", f_bold_c)
    ws4.write_formula(9, 1, "=SUM(B6:B9)", f_good_int, 6400)
    ws4.write_formula(9, 2, "=SUM(C6:C8)", f_num, 8500)
    ws4.write_formula(9, 3, "=SUM(D6:D8)", f_num, 6000)
    ws4.write_formula(9, 4, "=SUM(E6:E8)", f_num, 2500)
    ws4.write_formula(9, 5, "=SUM(F6:F9)", f_good_int, 6400)

    section(ws4, 11, 6, "二、三家供应商按份额分单 + 最小圆盘包装（300 颗/盘）凑整不超买（浅黄底可改）")
    thead(ws4, 12, ["供应商与参数", "目标份额 / 总需求", "整盘包装量 (颗)", "传统各自向上凑整盘 (超买)", "IPC 逐家凑盘动态重算剩余", "差异说明"])
    # Excel rows 14..18 (0-based 13..17)
    ws4.set_row(13, 21)
    ws4.write(13, 0, "本次总采购净需求 (颗)", f_txt_l)
    ws4.write_number(13, 1, 1000, f_in_int)
    ws4.write_number(13, 2, 300, f_in_int)
    ws4.write(13, 3, "-", f_txt_c)
    ws4.write(13, 4, "-", f_txt_c)
    ws4.write(13, 5, "浅黄底可改（如改 1,400 照样零超买）", f_txt_l)

    sup_rows = [
        ("一供 S1 目标份额", 0.50, "=CEILING($B$14*B15,$C$14)", 600, "=MIN($B$14,CEILING($B$14*B15,$C$14))", 600, "一供先按 50% 凑满 2 整盘 = 600 颗"),
        ("二供 S2 目标份额", 0.30, "=CEILING($B$14*B16,$C$14)", 300, "=MIN($B$14-E15,CEILING(($B$14-E15)*(B16/(B16+B17)),$C$14))", 300, "剩余 400 颗按 30/(30+20)=60% 重算凑 1 整盘 = 300 颗"),
        ("三供 S3 目标份额 (尾数收口)", 0.20, "=CEILING($B$14*B17,$C$14)", 300, "=MAX(0,$B$14-E15-E16)", 100, "尾数 100 颗精准收口（下波次自动记账追平份额）"),
    ]
    for off, r in enumerate(sup_rows):
        rn = 14 + off
        ws4.set_row(rn, 21)
        ws4.write(rn, 0, r[0], f_txt_l)
        ws4.write_number(rn, 1, r[1], f_in_pct)
        ws4.write_formula(rn, 2, "=$C$14", f_num, 300)
        ws4.write_formula(rn, 3, r[2], f_num, r[3])
        ws4.write_formula(rn, 4, r[4], f_good_int, r[5])
        ws4.write(rn, 5, r[6], f_txt_l)

    ws4.set_row(17, 22)
    ws4.write(17, 0, "三家下单合计 / 超买呆滞核对", f_bold_c)
    ws4.write_formula(17, 1, "=SUM(B15:B17)", f_pct1, 1.0)
    ws4.write(17, 2, "-", f_txt_c)
    ws4.write_formula(17, 3, "=SUM(D15:D17)", f_bad_int, 1200)
    ws4.write_formula(17, 4, "=SUM(E15:E17)", f_good_int, 1000)
    ws4.write_formula(17, 5, "=\"传统多买呆滞 \"&(D18-B14)&\" 颗；IPC 超买 = \"&(E18-B14)&\" 颗\"", f_good_txt, "传统多买呆滞 200 颗；IPC 超买 = 0 颗")
    widths(ws4, [28, 20, 18, 24, 24, 40])
    ws4.freeze_panes(5, 0)

    # =========================================================================
    # Sheet 5: 题5_改图四笔账与滚动成本 (V09 / V10 / Cost Forecast)
    # =========================================================================
    ws5 = wb.add_worksheet("题5_改图四笔账与滚动成本")
    banner(ws5, 6, "试金题 5（对应 V09 / V10 & 滚动成本预测）：研发改图签字前四笔总账 + 老料/在途/新购滚动毛利预测",
           "上半题算清研发改图纸是“马上硬切”还是“用完老料软切”；下半题算清原材料涨价隔几周真正吃掉产品毛利。")
    section(ws5, 3, 6, "一、研发改图（ECN）签字前四笔连锁总账对比（单位：万元，浅黄底可改）")
    thead(ws5, 4, ["成本科目", "业务底数 (可改)", "传统 PDM 审图只看到的账", "IPC 立即硬切总账", "IPC 用完老料软切总账", "说明"])
    # Excel rows 6..10 (0-based 5..9)
    ecn_rows = [
        ("1. 库房未消化老料报废金额 (万元)", 11.0, ("0", 0.0, f_dec1), ("=B6", 11.0, f_bad_dec1), ("0", 0.0, f_good_dec1), "硬切直接报废 11 万老料；软切先把老料装完出货报废为 0"),
        ("2. 旧专模未摊销完净值冲销 (万元)", 30.0, ("0", 0.0, f_dec1), ("=B7", 30.0, f_dec1), ("=B7", 30.0, f_dec1), "旧模具原值 60 万尚余 50% 未摊完，切新图即需核销"),
        ("3. 新图纸开模与工装改造费 (万元)", 18.0, ("=B8", 18.0, f_dec1), ("=B8", 18.0, f_dec1), ("=B8", 18.0, f_dec1), "研发改图申请单纸面上唯一常写的直接改模费"),
        ("4. 挤占共用测试台架致并行项目延期罚金 (万元)", 6.0, ("0", 0.0, f_dec1), ("=B9", 6.0, f_dec1), ("=B9", 6.0, f_dec1), "新图复测占共用热标定台架 4 天，并行项目顺延赔 1.5 万/天"),
    ]
    for off, r in enumerate(ecn_rows):
        rn = 5 + off
        ws5.set_row(rn, 21)
        ws5.write(rn, 0, r[0], f_txt_l)
        ws5.write_number(rn, 1, r[1], f_in_dec1)
        for ci, cell_spec in enumerate(r[2:5], 2):
            if cell_spec[0].startswith("="):
                ws5.write_formula(rn, ci, cell_spec[0], cell_spec[2], cell_spec[1])
            else:
                ws5.write_number(rn, ci, cell_spec[1], cell_spec[2])
        ws5.write(rn, 5, r[5], f_txt_l)

    ws5.set_row(9, 22)
    ws5.write(9, 0, "研发改图签字前真实综合总代价 (万元)", f_bold_c)
    ws5.write(9, 1, "-", f_txt_c)
    ws5.write_formula(9, 2, "=SUM(C6:C9)", f_bad_dec1, 18.0)
    ws5.write_formula(9, 3, "=SUM(D6:D9)", f_bad_dec1, 65.0)
    ws5.write_formula(9, 4, "=SUM(E6:E9)", f_good_dec1, 54.0)
    ws5.write_formula(9, 5, "=\"传统漏算 \"&(D10-C10)&\" 万；软切比硬切立省 \"&(D10-E10)&\" 万\"", f_good_txt, "传统漏算 47 万；软切比硬切立省 11 万")

    section(ws5, 11, 6, "二、产品滚动成本预测（Cost Forecast）：老库存 -> 在途锁价 -> 涨价新购按周先进先出穿透（浅黄底可改）")
    thead(ws5, 12, ["批次层 / 周次", "数量或周产量 (台)", "单台物料+制造落地成本 (元)", "产品净售价 (元)", "传统静态标准毛利率", "IPC 滚动真实毛利率"])
    # Excel rows 14..16 (0-based 13..15)
    ws5.set_row(13, 21)
    ws5.write(13, 0, "参数1：库房低价老料可支撑台数 / 单台成本", f_txt_l)
    ws5.write_number(13, 1, 400, f_in_int)
    ws5.write_number(13, 2, 700, f_in_int)
    ws5.write_number(13, 3, 1000, f_in_int)
    ws5.write_formula(13, 4, "=(D14-C14)/D14", f_pct1, 0.30)
    ws5.write(13, 5, "毛利红线 22.0%（第 3 周起跌破红线预警）", f_txt_l)

    ws5.set_row(14, 21)
    ws5.write(14, 0, "参数2：在途已锁价单可支撑台数 / 单台成本", f_txt_l)
    ws5.write_number(14, 1, 300, f_in_int)
    ws5.write_number(14, 2, 750, f_in_int)
    ws5.write_formula(14, 3, "=D14", f_num, 1000)
    ws5.write_formula(14, 4, "=(D15-C14)/D15", f_pct1, 0.30)
    ws5.write(14, 5, "在途订单锁在调价前中间价 750 元", f_txt_l)

    ws5.set_row(15, 21)
    ws5.write(15, 0, "参数3：远期供应商涨价后新购单台成本", f_txt_l)
    ws5.write_number(15, 1, 9999, f_num)
    ws5.write_number(15, 2, 830, f_in_int)
    ws5.write_formula(15, 3, "=D14", f_num, 1000)
    ws5.write_formula(15, 4, "=(D16-C14)/D16", f_pct1, 0.30)
    ws5.write(15, 5, "新购涨到 830 元（单台毛利仅 17.0%）", f_txt_l)

    # 4 rolling weeks W01..W04 (Excel rows 17..20, 0-based 16..19), 250 units/wk
    # W01 (0..250): 250 OH@700 -> 700.00 (GM 30.0%)
    # W02 (250..500): 150 OH@700 + 100 SR@750 -> 720.00 (GM 28.0%)
    # W03 (500..750): 200 SR@750 + 50 FW@830 -> 766.00 (GM 23.4%)
    # W04 (750..1000): 250 FW@830 -> 830.00 (GM 17.0% < 22% breach!)
    cached_costs = [700.0, 720.0, 766.0, 830.0]
    for w_i in range(4):
        rn = 16 + w_i
        r_ex = rn + 1
        prev_cum = "0" if w_i == 0 else f"SUM($B$17:B{r_ex-1})"
        cur_cum = f"SUM($B$17:B{r_ex})"
        q_oh = f"MAX(0,MIN({cur_cum},$B$14)-MIN({prev_cum},$B$14))"
        q_sr = f"MAX(0,MIN({cur_cum},$B$14+$B$15)-MAX({prev_cum},$B$14))"
        q_fw = f"MAX(0,B{r_ex}-({q_oh})-({q_sr}))"
        uc_f = f"=((({q_oh})*$C$14)+(({q_sr})*$C$15)+(({q_fw})*$C$16))/MAX(1,B{r_ex})"
        gm_f = f"=($D$14-C{r_ex})/$D$14"
        c_val = cached_costs[w_i]
        g_val = (1000.0 - c_val) / 1000.0
        ws5.set_row(rn, 22)
        ws5.write(rn, 0, f"第 {w_i+1} 周 (W0{w_i+1}) 计划完工", f_txt_l)
        ws5.write_number(rn, 1, 250, f_in_int)
        ws5.write_formula(rn, 2, uc_f, f_dec2, c_val)
        ws5.write_formula(rn, 3, "=$D$14", f_num, 1000)
        ws5.write_formula(rn, 4, "=($D$14-$C$14)/$D$14", f_pct1, 0.30)
        ws5.write_formula(rn, 5, gm_f, f_bad_pct if g_val < 0.22 else f_good_pct, g_val)

    wb.close()
    print(f"[XLSX OK] Wrote {OUT_XLSX} ({OUT_XLSX.stat().st_size / 1024:.1f} KB, 6 sheets, live Excel formulas + cached values)")
    return OUT_XLSX


if __name__ == "__main__":
    build_workbook()
