# IPC Core Open Benchmarks v2.4：无菌决策质量与算力开源验证套件

> **面向 IPC 统御计算引擎（IPC Orchestration Compute Engine）的零依赖、可审计、洁净室原生 C++17 核心算法微内核与八大可复现验证套件（附 Python 15 项独立交叉对账、十三大免安装网页交互沙盘与带公式 Excel 早会试金题）**

[![License](https://img.shields.io/badge/License-Non--Commercial_Reproducibility_%7C_No_Patent_Grant-b03a2e.svg)](../LICENSE)
[![C++ Standard](https://img.shields.io/badge/C%2B%2B-17-2ea043.svg)](https://en.cppreference.com/w/cpp/17)
[![Interactive Demo](https://img.shields.io/badge/Online_Sandbox-13_Live_Scenarios-0969da.svg)](https://gritmeng.github.io/Value-Chain-Physics/demo/)

---

> [!IMPORTANT]
> **关于开源边界、知识产权保护与验证目的的正式声明**
>
> 1. **五种零门槛验真路径**：不熟悉 C++ 编译的管理者、学者与同行，可直接打开 [**免安装浏览器十三大交互沙盘 (`demo/index.html`)**](https://gritmeng.github.io/Value-Chain-Physics/demo/) 实时改数对比，或直接下载 [**《十行数据早会验真试金题（带公式 .xlsx）》**](../demo/IPC_十行数据早会验真试金题_带公式版.xlsx) 在 Excel 内核对，或在下载仓库 ZIP 后直接双击 [`RUN_DEMO.bat`](../RUN_DEMO.bat)（无编译器自动降级为 Python 零依赖 15 项数学验真并弹出本地沙盘），或下载 [**《One Plan（IPC）企业级白皮书（公开版 PDF）》**](../docs/One_Plan_IPC_企业级白皮书_公开版.pdf)，或前往 [**GitHub Releases (`v2.4-video-demos`)**](https://github.com/GritMeng/Value-Chain-Physics/releases/tag/v2.4-video-demos) 下载免装编译器 Windows x64 一键实测包（内含静态编译 8 套 `.exe`、带公式 Excel 试金题与 `V01–V14` 全套 14 集 1080p 实机演示视频）。
> 2. **严格的商业机密与专利隔离边界**：本目录仅公开脱敏后的最小完备数学模型与 C++17 可审计微内核，**不包含**生产级 IPC 统御计算引擎第 2 层确定性内存计算核底层结构、第 1 层透明业务底座完整物理表、并发沙箱源码或企业工作台平台。20 项国家发明专利布局（5 项已授权、10 项实审、5 项公开流程中；权利人：爱彼希科技（北京）有限公司）100% 保留（详见仓库根目录 [`LICENSE`](../LICENSE)）。
> 3. **开源验证目的**：向全球学者、审稿人、架构师与制造业同行证明，IPC 统御计算引擎（统御计算 / Orchestration Computing）的核心决策质量（排序耦合解耦、组替代盘活、跨组孤腿原子置换与计划单上限封顶、CODP 两层定位、零预测冲减三态路由、先齐套再切瓶颈配额与逆向重展防超买、跨 CODP 两阶段推拉排产、价值链网络先序区间与维度规划、全链路强耦合一盘棋传导）与大规模线性/准线性算力响应在数学与工程上 100% 可复现、可审计。

---

## 八大可复现验证套件总览 (8 Auditable C++17 & Python Verification Suites)

| 序号 | 可执行测试目标 | 验证的核心原创机理 | 关键确定性断言结果 |
| :---: | :--- | :--- | :--- |
| **1** | `test_delivery_precision` | **《排序耦合定律》（2 需求 × 3 料 × 4 周期 + 通用多需求正交解耦）+ CSR 邻接索引与预分配游标真零堆内存回滚** | 传统静态锁库致 $D_2$ 延期 1 天、现货闲置 3 天；IPC 两阶段解耦双双准时（0 延期）；缺料查询经 `WatermarkRollbackArena` 游标回滚实现热路径 0 次堆扩容与全树零残留 |
| **2** | `test_substitution_rules` | **成套组替代（`¥11,000` 长板 vs `¥1,000` 短板拉快）+ 不完全替代（主料锚定 `30%` 红线 & 单向属性门槛）+ Class 1/3 配额重归一化** | 总成本 `¥23,000 -> ¥12,000`，净省现金 `¥11,000/套` 且呆滞归零；主料缺料至 `500` 时现有系统副料占比飙至 `37.5%` 违约，IPC 精准截断 `214` 颗（`29.97%`）；`1,000` 颗按 `MPQ=300` 精准收敛 `600+300+100` |
| **3** | `test_codp_positioning` | **推拉解耦点（CODP）两层非补偿定位 + 元层规则重构 $\Phi$ 移点影子收益（3 层 6 节点）** | Gate 1 一票淘汰 42d 芯片；沙漏腰部裸机池使安全库存台数直降 `50.0%`（`640 -> 320`）、资金直降 `62.5%`（`¥51.2万 -> ¥19.2万`）；旧工艺早镭雕自动弹出 `¥32.0万` 影子收益 |
| **4** | `test_push_pull_router` | **废除孤立预测冲减：推式防首日独占日切割 + 拉式超额 `Mode A / B / C` 三态路由** | `W1 800k` 精确平准切割至 `D1..D6`（`480k + 320k` 守恒）；节奏前移 `Mode A` 零虚买、真增量 `Mode B/C` 精准分流 |
| **5** | `test_itp_iop_alignment` | **ITP 齐套先行与最紧瓶颈（`Most-Gating`）战略保底+触顶循环注水公平切分、逆向重展防超买及连续平坦防波堤阻断** | 双区标准算例 `6,000` 共用件切为 `4,000 + 2,000` 并消除 `3,000` 颗超买呆滞；四区域 × 三共用池算例自动识别 `RF_PA_2X` 瓶颈（`7,500` 台守恒并消除 `8,000` 颗超买），执行期保住常规区 `100%` 交付 |
| **6** | `test_two_stage_iop_network` | **跨 CODP 两阶段受限推拉排产（`Push-IOP + Pull-IOP`）+ 价值链网络先序区间 `[rank..end]` $O(1)$ 子树代数、维度规划（`GE/EQ`）与国别认证位掩码剪枝、菱形 DAG 去重守恒及逆向 `Where-Used` 反查** | 传统按后道 1 天静态提前期盲目承诺致 `550` 台爽约违约，IPC 两阶段联动诚实承诺 `EU=D4, AF=D5, LATAM=D6`（`0` 爽约、拦截越界急单 `150` 台）；先序区间 `[1..7]` $O(1)$ 包含判定 + 菱形共用件流量 `100+200=300` 精确守恒 + 逆向精准反查双顶层成品 |
| **7** | `stress_benchmark_2m` | **500,000 并发需求 × 2,000,000 活跃物料（+200,000 休眠对照）× 20 层价值链 DAG 极限压测 + 复跑确定性哈希 + 220 万料号增量在线模拟** | 真实构建 `L0..L19` 20 层 `425 万` 跨层共享 BOM 边与 `20 万` 无需求休眠料号：需求驱动剪枝（休眠 `PO=0`）+ Kahn 拓扑排序 + 20 层级联消纳 + 50 万需求连续平坦防波堤核心亚秒级完成（峰值内存约几百兆）；另验 `Run1 == Run2` 比特级确定性哈希、100 万次 $O(1)$ 子树查询，以及 `+50,000` 插单 / `-5,000` 底层芯片砍单亚毫秒级局部穿透（跳过 `>99.9%` 无关节点） |
| **8** | `test_coupled_enterprise_chain` | **跨组孤腿原子置换（`A1@Group1 + B2@Group2` 禁混凑纯组 + 逐层计划单上限封顶守恒）+ 全链路 Non-IID 同源强耦合一盘棋传导（组替代清尾 $\leftrightarrow$ 拍板前 ECN 算总账 $\leftrightarrow$ 共用测试台架 RCPSP $\leftrightarrow$ 周现金流吸收壁 $\leftrightarrow$ AI 红队拦截与自然人三方盲签）** | 传统禁混卡死 `0` 套、孤腿呆滞 `200` 颗，IPC 借兼容单 1 跳换腿凑齐 `100` 套纯组（孤腿 `0`、计划单越界 `0`、不兼容原子回滚）；同一套底数下软切 ECN 总账 `54.0 万`、硬切飙至 `65.0 万`，共用测试台架挤占致并行项目顺延 `8 天`，现金跌穿吸收壁与 AI 虚报供给均被确定性门禁硬拦截 |

---

## 一键本地运行、免编译器验真与双发对账 (Quick Start: Zero External Dependencies)

- **免编译器双击即跑（推荐 GitHub `Download ZIP` 用户）**：在仓库根目录或本目录直接运行 `RUN_DEMO.bat`（Linux/macOS 运行 `./run_demo.sh`）。脚本优先运行预编译 `bin\*.exe`，若未带二进制则自动探测本机 `MSVC cl.exe / MinGW g++ / clang++` 编译并执行全部 8 组套件；本机未装 C++ 编译器时自动无缝切换至零依赖 Python 15 项数学对账并打开本地 13 场景交互沙盘。
- **预编译独立便携包**：前往 [GitHub Releases (`v2.4-video-demos`)](https://github.com/GritMeng/Value-Chain-Physics/releases/tag/v2.4-video-demos) 下载 `IPC_Core_Open_Benchmarks_v2.4_Win64_Portable.zip`，解压后无需安装任何编译器或运行库，双击 `RUN_BENCHMARK.bat` 即可运行全部 8 套原生 x64 压测程序。

### Windows 一键运行（自动兼容预编译 / 本机编译 / 零编译器 Python 验真）

```cmd
.\RUN_DEMO.bat
```

### Windows 开发者强制重新编译并运行全部 8 组套件 + Python 15 项交叉对账

```cmd
.\compile_and_run.bat
```

### Linux / macOS 一键脚本或跨平台 CMake 编译与验证

```bash
chmod +x run_demo.sh compile_and_run.sh && ./run_demo.sh
```

或使用标准 CMake：

```bash
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release
python3 verifier/cross_validator.py
```

详细数学方程与算例推导见 [`docs/MATHEMATICAL_SPEC.md`](docs/MATHEMATICAL_SPEC.md)。

> **性能双档口径透明说明**：① **开源纯内存微内核（亚秒级、几百兆内存）**：`stress_benchmark_2m`（v2.4）在连续平坦开放寻址防波堤（`FlatQuotaFirewallTable`）下验证 50 万需求 × 200 万活跃节点（含 20 万休眠剪枝 `PO=0`）× 20 层 DAG 净算、二次复跑指纹一致与 220 万料号局部在线模拟，核心算子耗时为亚秒级、峰值内存几百兆（不含磁盘 I/O 与复杂排程约束）；② **工业级全网端到端实测（不到 5 分钟）**：在单台 32–64GB 内存普通商用笔记本或单路工作站（零 GPU）上，IPC 统御计算引擎（IPC Deterministic Orchestration Compute Engine）对 50 万需求 × 20 层 BOM × 200 万活跃物料（另含 20 万无需求休眠对照 `PO=0`）、168 条有限产能产线、共享治具池与 24h 防氧化窗口完成全网核心计算与常规计划落盘全程**不到 5 分钟**（纯内存排程核心不到 1 分钟，含约 2,850 万条全链供需追溯写盘约 3 分钟，0 产线/治具/防氧化过载、守恒误差 0.0、二次冷跑哈希完全一致；220 万料号常驻内存在线模拟插单/砍单响应 11–31 毫秒）。

---

## 许可协议与专利权保留声明 (License & Patent Notice)

本目录公开代码适用仓库根目录 [**LICENSE**](../LICENSE) 第 2 条与第 3 条：

- **非商业学术复现与企业内部评估专用许可**：允许高校、审稿人、研究者及企业技术团队在**非生产环境**下自由下载、编译、跑数验证与基准复现；严禁任何形式的生产环境部署、商业集成、付费咨询交付、转售或再授权（代码按“原样 AS IS”提供）；
- **专利权完全保留（NO PATENT LICENSE）**：20 项国家发明专利布局（5 项已授权、10 项实审、5 项公开流程中；权利人：爱彼希科技（北京）有限公司）100% 保留，不因本公开测试包授予任何明示或默示专利许可。商业引擎许可联系：`gritmeng@outlook.com`。
