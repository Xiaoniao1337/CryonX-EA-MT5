# CryonX EA MT5 v1.3 (MT5) — Architecture Review, `.MQ5` Source Notes & `XAUUSD` Set Presets

> **Documentation & Downloads:** [Full .MQ5 Source Architecture & Specs (EN)](https://unex45.com/en/mql5/184-cryonx-ea-mt5-source-code/) · [中文完整 .MQ5 源码解析与文档](https://unex45.com/mql5/184-cryonx-ea-mt5-source-code/) · [Free .EX5 Strategy Tester Build (EN)](https://unex45.com/en/resource/88/) · [免费编译版回测下载 (中文)](https://unex45.com/resource/88/)

![CryonX EA MT5 MT5 Cover](https://unex45.com/wp-content/uploads/2026/11/unex45-hd-cover-157590.jpg)

## 1. Executive Summary

**CryonX EA MT5** (`v1.3`) is a **MT5 Expert Advisor (EA)** engineered for `XAUUSD` on the `M15 / H1` timeframe. This repository provides:
- Technical breakdown of the entry, filter, and risk-management architecture
- Open-source MQL5 execution/drawdown guard header ([`include/CryonXEAMT5RiskGuard.mqh`](include/CryonXEAMT5RiskGuard.mqh)) for ECN & Prop Firm environments
- Baseline Strategy Tester optimization preset ([`presets/CryonX-EA-MT5_RawSpread_M15.set`](presets/CryonX-EA-MT5_RawSpread_M15.set))

| Specification | Details |
| :--- | :--- |
| **Strategy / Tool Name** | CryonX EA MT5 (CryonX EA MT5) |
| **Category** | MT5 Expert Advisor (EA) / 自动交易策略 (EA) |
| **Version** | `v1.3` |
| **Recommended Symbols** | `XAUUSD` |
| **Primary Timeframe** | `M15 / H1` |
| **Original Author** | Solomon Din (Rating ★ 2.89) |
| **Compilable `.MQ5` Reference** | [https://unex45.com/en/mql5/184-cryonx-ea-mt5-source-code/](https://unex45.com/en/mql5/184-cryonx-ea-mt5-source-code/) |
| **Free `.EX5` Backtest Package** | [https://unex45.com/en/resource/88/](https://unex45.com/en/resource/88/) |

## 2. Strategy Architecture & Execution Logic (English)

### 核心策略与算法拆解：不是量子玄学，而是多层结构过滤

CryonX 的核心卖点容易被“量子”二字带偏。从工程视角拆解，它的本质是**多层条件串联的突破/结构确认模型**：先由波动结构层（Volatility Cortex）读取当前市场能量状态并重新校准内部参数，再由方向网格层（Directional Mesh）判断宏观与微观方向流向是否一致，接着流动性扫描器识别机构挂单堆积区，最后由执行矩阵在多个候选路径中挑选统计稳定性最高的入场点。所谓“多向量入场”，即开仓前必须同时满足结构对称性、动能方向、流动性集中度、波动扩张/收缩特征五类条件，任一不通过即放弃交易。

这意味着它的交易频率天然偏低——它对“完美结构”的执念远高于普通趋势 EA。从实盘信号与回测特征看，它更接近**事件驱动型结构交易**而非全天候刷单。理解这一点，你才不会用“每周多少单”的错误指标去评估它。

### 实盘运行条件与参数建议：XAUUSD 的点差是生死线

- **品种与周期**：官方主推 XAUUSD，推荐 H1；M15 可作为激进配置但噪音显著增加，需相应放大过滤阈值。

- **资金门槛**：官方标注 500 美元以上为稳健起点，100 美元为高风险配置。以黄金每手波动计算，100 美元账户几乎只能跑最小手数，回撤容忍度极低，不建议作为长期方案。

- **杠杆与经纪商**：最低 1:20；强烈建议低点差 ECN。黄金点差从 15 点到 40 点，对这类结构入场策略的盈亏比侵蚀差异巨大，务必优先测试点差成本而非只看回测收益曲线。

- **参数调优路径**：先用默认参数跑 2~4 周模拟，观察实际开仓频率与最大单笔回撤，再决定是否收紧波动过滤阈值，切忌一开始就大幅改参。

### 风控机制与 Prop Firm 适配评估

该 EA 明确声明**不使用马丁、不使用网格、不做非受控加仓**，这是它相对多数黄金 EA 的核心差异点。Stability Shield 模块负责监控风险负载、识别异常波动并触发保护。对于 FTMO 等 Prop Firm 考核，这套架构在“无加仓爆仓风险”层面是合格的，但需注意两点：其一，Prop Firm 通常对**单日回撤与总回撤**有硬性限制，而黄金在新闻窗口的跳空与滑点可能让保护逻辑来不及反应，建议在考核账户上手动屏蔽非农、CPI 等高冲击时段；其二，MQL5 评分为 2.89，说明实盘体验存在争议，务必先用 demo 验证其在你经纪商环境下的真实表现，再投入考核资金。

### 版本交付优势与安装指引

MQL5 市场出售的是**编译后的 .ex5 黑盒**，你无法查看逻辑、无法调整核心参数、无法针对自身经纪商点差做底层适配，且绑定账号。UNEX45 提供的是 **1.3 版本完整 .mq5 源码**，可在 MetaEditor 中直接阅读、编译、修改，无账号限制。这意味着你可以：核验其是否真的不含马丁/网格、按经纪商点差调整过滤阈值、针对自营考核规则改造风控模块。安装步骤：将 .mq5 放入 MQL5/Experts 目录，MetaEditor 编译，挂载至 XAUUSD H1 图表，启用自动交易并确认允许 DLL 导入（若源码含相关调用）。

## 3. Strategy Tester Charts & Live Execution Snapshots

![CryonX EA MT5 Backtest & Signal Chart #1](https://unex45.com/wp-content/uploads/2026/11/mql5-shot-157590-1-e917f7ba.png)

![CryonX EA MT5 Backtest & Signal Chart #2](https://unex45.com/wp-content/uploads/2026/11/mql5-shot-157590-2-f76e2c25.png)

![CryonX EA MT5 Backtest & Signal Chart #3](https://unex45.com/wp-content/uploads/2026/11/mql5-shot-157590-3-465eb4ee.png)

![CryonX EA MT5 Backtest & Signal Chart #4](https://unex45.com/wp-content/uploads/2026/11/mql5-shot-157590-4-75ea5378.png)

## 4. Technical FAQ (English)

**Q: What is the difference between MQL5 Market ($559) and UNEX45 CryonX EA MT5 full source code (UNEX45 source edition)?**  
MQL5 Market sells a locked compiled .ex5 binary limited to fixed activations. UNEX45 delivers the complete, readable, compilable 1:1 .mq5 source code with zero account locks and full freedom to customize or compile in MetaEditor.

**Q: Can I run CryonX EA MT5 on unlimited live accounts and Prop Firm challenges?**  
Yes. Because you own the unrestricted .mq5 source code, there are no account number limits, DLL dependencies, or expiration locks—suitable for personal live accounts and Prop Firm evaluations.

**Q: What symbols, timeframe, and account type are recommended for CryonX EA MT5?**  
Recommended trading symbol is XAUUSD on M15 / H1 with a low-spread Raw/ECN broker and continuous VPS uptime.

**Q: How do I receive future version updates after buying?**  
Every purchase is permanently bound to your UNEX45 account. Whenever we upload an updated version of CryonX EA MT5, download the latest source package free inside Account → My Orders.

---

## 5. 中文策略架构深度解析（CryonX EA MT5 v1.3）

### 核心策略与算法拆解：不是量子玄学，而是多层结构过滤

CryonX 的核心卖点容易被“量子”二字带偏。从工程视角拆解，它的本质是**多层条件串联的突破/结构确认模型**：先由波动结构层（Volatility Cortex）读取当前市场能量状态并重新校准内部参数，再由方向网格层（Directional Mesh）判断宏观与微观方向流向是否一致，接着流动性扫描器识别机构挂单堆积区，最后由执行矩阵在多个候选路径中挑选统计稳定性最高的入场点。所谓“多向量入场”，即开仓前必须同时满足结构对称性、动能方向、流动性集中度、波动扩张/收缩特征五类条件，任一不通过即放弃交易。

这意味着它的交易频率天然偏低——它对“完美结构”的执念远高于普通趋势 EA。从实盘信号与回测特征看，它更接近**事件驱动型结构交易**而非全天候刷单。理解这一点，你才不会用“每周多少单”的错误指标去评估它。

### 实盘运行条件与参数建议：XAUUSD 的点差是生死线

- **品种与周期**：官方主推 XAUUSD，推荐 H1；M15 可作为激进配置但噪音显著增加，需相应放大过滤阈值。

- **资金门槛**：官方标注 500 美元以上为稳健起点，100 美元为高风险配置。以黄金每手波动计算，100 美元账户几乎只能跑最小手数，回撤容忍度极低，不建议作为长期方案。

- **杠杆与经纪商**：最低 1:20；强烈建议低点差 ECN。黄金点差从 15 点到 40 点，对这类结构入场策略的盈亏比侵蚀差异巨大，务必优先测试点差成本而非只看回测收益曲线。

- **参数调优路径**：先用默认参数跑 2~4 周模拟，观察实际开仓频率与最大单笔回撤，再决定是否收紧波动过滤阈值，切忌一开始就大幅改参。

### 风控机制与 Prop Firm 适配评估

该 EA 明确声明**不使用马丁、不使用网格、不做非受控加仓**，这是它相对多数黄金 EA 的核心差异点。Stability Shield 模块负责监控风险负载、识别异常波动并触发保护。对于 FTMO 等 Prop Firm 考核，这套架构在“无加仓爆仓风险”层面是合格的，但需注意两点：其一，Prop Firm 通常对**单日回撤与总回撤**有硬性限制，而黄金在新闻窗口的跳空与滑点可能让保护逻辑来不及反应，建议在考核账户上手动屏蔽非农、CPI 等高冲击时段；其二，MQL5 评分为 2.89，说明实盘体验存在争议，务必先用 demo 验证其在你经纪商环境下的真实表现，再投入考核资金。

### 版本交付优势与安装指引

MQL5 市场出售的是**编译后的 .ex5 黑盒**，你无法查看逻辑、无法调整核心参数、无法针对自身经纪商点差做底层适配，且绑定账号。UNEX45 提供的是 **1.3 版本完整 .mq5 源码**，可在 MetaEditor 中直接阅读、编译、修改，无账号限制。这意味着你可以：核验其是否真的不含马丁/网格、按经纪商点差调整过滤阈值、针对自营考核规则改造风控模块。安装步骤：将 .mq5 放入 MQL5/Experts 目录，MetaEditor 编译，挂载至 XAUUSD H1 图表，启用自动交易并确认允许 DLL 导入（若源码含相关调用）。

### 常见问题解答（FAQ）

**问：CryonX EA 是马丁格尔或网格策略吗？**  
答：不是。官方架构明确声明不使用马丁、不使用网格、不做非受控加仓，采用多向量条件确认后单笔开仓的结构化逻辑。你可以通过本站提供的完整源码逐行核验，这一点是黑盒 .ex5 无法做到的。

**问：CryonX EA 适合 FTMO 等 Prop Firm 考核吗？**  
答：架构层面合格：无加仓爆仓风险，Stability Shield 提供风险负载保护。但黄金新闻窗口的滑点可能触及单日回撤限制，建议在考核账户上手动规避非农、CPI 等高冲击时段，并先用 demo 验证。

**问：最低需要多少资金才能运行 CryonX？**  
答：官方标注 500 美元以上为稳健配置，100 美元为高风险最低门槛。以黄金最小手数波动计算，100 美元账户回撤容忍极低，不建议长期使用，建议至少 500 美元起步。

**问：为什么 XAUUSD 必须用低点差 ECN 经纪商？**  
答：该策略交易频率偏低，盈亏比依赖精确入场。黄金点差从 15 点到 40 点差异巨大，高点差会直接吞掉结构入场带来的边际优势，因此点差成本比回测收益率更值得优先测试。

**问：MQL5 评分只有 2.89，还值得用吗？**  
答：评分反映部分用户实盘体验分歧，可能源于经纪商点差、周期配置或预期错配。建议不盲信评分也不盲信回测，用本站源码在自身环境跑 2~4 周 demo，以实际开仓频率与回撤数据决策。

**问：源码版和 MQL5 市场编译版有什么区别？**  
答：MQL5 市场交付的是绑定账号的 .ex5 黑盒，无法查看逻辑或修改核心参数。本站提供 1.3 版完整 .mq5 源码，可编译、可阅读、可针对经纪商点差与风控规则改造，无账号限制。

## 6. Repository Files & Quick Start

1. **Risk & Spread Guard (`include/CryonXEAMT5RiskGuard.mqh`)**: Drop into `MQL5/Include/` when customizing `.MQ5` source code to enforce hard ECN spread caps and FTMO/Prop Firm daily equity drawdown limits.
2. **Baseline Preset (`presets/CryonX-EA-MT5_RawSpread_M15.set`)**: Load in MetaTrader 5 Strategy Tester (`Every tick based on real ticks` recommended over 2022–2026 historical data).
3. **Full 1:1 Compilable `.MQ5` Source Code & Updates**: [https://unex45.com/en/mql5/184-cryonx-ea-mt5-source-code/](https://unex45.com/en/mql5/184-cryonx-ea-mt5-source-code/) · [中文通道](https://unex45.com/mql5/184-cryonx-ea-mt5-source-code/)
4. **Free `.EX5` Community Release**: [https://unex45.com/en/resource/88/](https://unex45.com/en/resource/88/) · [中文免费下载](https://unex45.com/resource/88/)

## 7. Related MetaTrader 5 Quant Repositories

- [Allylla Pullback Bot (MT5 v3.10)](https://github.com/Xiaoniao1337/Allylla-Pullback-Bot-MT5)
- [MoonDog EA (MT5 v4.40)](https://github.com/Xiaoniao1337/MoonDog-EA-MT5)
- [Hedgehog MT5 (MT5 v1.00)](https://github.com/Xiaoniao1337/Hedgehog-MT5-EA)
- [Complete MetaTrader 4/5 EA & Source Library — UNEX45](https://unex45.com/en/)
