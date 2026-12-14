# 26.3.1 Test Plan — Advance Timing Support for KM86

**Author:** Gaurav Ajay Raj Singh  
**Revision:** 0.2 (14 Dec 2026) — filled Introduction, Test Strategy, and Test Cases  
**Classification:** Altera Confidential  
**LZ:** [QS-31595](https://altera-corp.atlassian.net/browse/QS-31595) — Advance Timing Support for KM86 (ww44'26 Addendum: Fabric only)

Canonical Word copy: `Test_Plan_26.3.1_Advance_Timing_Support_for_KM86.docx`  
Swarm target: `depot/docs/validation/testplans/26.3.1/km/`

---

## 1. Objective

Validate 26.3.1 LZ **Advance Timing Support for KM86**.

## 2. Introduction

Kinneloa Mesa (KM) KM86 is the lead device for the KM family. For Quartus Prime **26.3.1**, Advance Timing Support is delivered as an **IDSB-minus (fabric-only)** capability so EAP customers can run simulation-based static timing analysis on core fabric designs while periphery timing collateral matures.

**QS-31595** commits simulation-based timing analysis support based on **0.8 RTL or greater**, with **Timing Status/Flag = Advance**. Engineering owner: Colin Ashworth. Validation owner: Gaurav Ajay Raj Singh.

Per [Quartus Device PLC](https://altera-corp.atlassian.net/wiki/spaces/swprocess/pages/139527789/Quartus+Device+PLC), IDSB requires a simulation-based timing model with Timing Intent 0.8 or greater and Timing Status/Flag = Advance or greater. Absolute delay numbers at Advance quality are engineering estimates and are subject to change; they are intended for system architecture studies, pipeline budgeting, and basic timing assessments — not production timing closure or QoR sign-off.

**Scope note (26.3.1):** Periphery timing is out of this LZ. Advance Periphery Timing Support is tracked under [QS-620400](https://altera-corp.atlassian.net/browse/QS-620400) (asked_in **27.1**).

## 3. Dependencies

### 3.1 Hardware/Software Requirements

Most recent build of Quartus Prime **26.3.1**.

### 3.2 Device family support

KM86 only for 26.3.1 (lead OPNs such as A27F031* and Virtual OPNs such as A27F027* when enabled). Fabric-only Advance timing; periphery deferred to QS-620400.

### 3.3 User Requirements

Familiarity with Quartus Compiler flow, Altera FPGA devices, and HDLs.

## 4. Test Strategy

### Validation Approach

Exercise KM86 Advance **fabric** timing models through Quartus Prime Pro ending in Timing Analyzer (QSTA). Use core-fabric constructs (LAB/ALM, fabric clocks, memory, DSP where enabled). Do not use periphery I/O timing closure for pass/fail.

Focus: model attach, Timing Status/Flag = Advance, timing report generation, no IEs, correct messages/logs. **QoR is out of scope.**

### Coverage Pillars

1. Device & model enablement  
2. Compile-to-timing flow  
3. Timing Analyzer reports  
4. Fabric resource arcs (LAB, clocks, memory, DSP with known limits)  
5. Multi-corner Advance models  
6. Messaging & GUI (Timing Analyzer + RTL/Tech Map)  
7. Negative / boundary (periphery deferred; unsupported DSP modes; no Final/Preliminary mislabel)

### Pass / Fail

| Result | Criteria |
| --- | --- |
| Pass | No IEs; Flag = Advance; fabric reports generate; messages correct; GUI opens |
| Fail | IE/crash; wrong flag; missing Advance model; bad/missing required messaging |
| Not fail | Absolute delay inaccuracy; placeholder routing near periphery; DSP model immaturity (unless IE / blocks reports) |

## 5. Test Cases

| TC ID | Title | Priority | Expected Result |
| --- | --- | --- | --- |
| ATS-KM86-001 | KM86 selectable with Advance timing model | P0 | Flag = Advance; no IE |
| ATS-KM86-002 | Full fabric compile reaches Timing Analyzer | P0 | Flow completes; Advance model in logs |
| ATS-KM86-003 | report_timing on fabric R2R paths | P0 | Report generated; no IE |
| ATS-KM86-004 | report_clocks / clock summary | P0 | Clocks reported; no IE |
| ATS-KM86-005 | Multi-corner Advance models | P1 | Each available corner loads/reports |
| ATS-KM86-006 | Fabric memory timing arcs | P1 | Memory paths analyzed or cleanly unconstrained |
| ATS-KM86-007 | Fabric DSP timing arcs (supported modes) | P1 | Timing results without IE |
| ATS-KM86-008 | Unsupported DSP modes messaging | P1 | Clear block/warning for sumof4 / sumof4 FIR |
| ATS-KM86-009 | Wide LUTRAM blocked messaging | P2 | Expected error for byte size > 8 |
| ATS-KM86-010 | Advance flag not Preliminary/Final | P0 | Flag is Advance only |
| ATS-KM86-011 | Correct Advance informational messages | P1 | Advance quality messaging; no Final claim |
| ATS-KM86-012 | No Internal Errors across fabric suite | P0 | Zero IEs |
| ATS-KM86-013 | Timing Analyzer GUI reports | P1 | GUI reports render |
| ATS-KM86-014 | RTL / Technology Map Viewer | P1 | Views open without IE |
| ATS-KM86-015 | SDC constraints on fabric paths | P1 | Constraints reflected; bad SDC → clear error |
| ATS-KM86-016 | Periphery timing out of scope (negative) | P1 | Gaps deferred to QS-620400 |
| ATS-KM86-017 | Virtual device KM86 timing smoke | P2 | Consistent Advance enablement |
| ATS-KM86-018 | Regression check-in | P1 | Smoke cases in regression |

Full steps are in the `.docx` table.

### Verilog designs (validation RTL)

Named Verilog tops live under `validation/ats_km86_advance_timing/` (see that README for file → TC mapping).

| TC ID | Verilog top module |
| --- | --- |
| ATS-KM86-001 | `ats_km86_001_device_selectable` |
| ATS-KM86-002 | `ats_km86_002_fabric_compile` |
| ATS-KM86-003 | `ats_km86_003_report_timing_r2r` |
| ATS-KM86-004 | `ats_km86_004_report_clocks` |
| ATS-KM86-005 | `ats_km86_005_multi_corner` |
| ATS-KM86-006 | `ats_km86_006_fabric_memory` |
| ATS-KM86-007 | `ats_km86_007_fabric_dsp_supported` |
| ATS-KM86-008 | `ats_km86_008_unsupported_dsp_messaging` |
| ATS-KM86-009 | `ats_km86_009_wide_lutram_blocked` |
| ATS-KM86-010 | `ats_km86_010_advance_flag_check` |
| ATS-KM86-011 | `ats_km86_011_advance_messages` |
| ATS-KM86-012 | `ats_km86_012_no_ie_suite` |
| ATS-KM86-013 | `ats_km86_013_timing_analyzer_gui` |
| ATS-KM86-014 | `ats_km86_014_rtl_tech_viewer` |
| ATS-KM86-015 | `ats_km86_015_sdc_constraints` |
| ATS-KM86-016 | `ats_km86_016_periphery_out_of_scope` |
| ATS-KM86-017 | `ats_km86_017_virtual_device_smoke` |
| ATS-KM86-018 | `ATS-KM86-018_regression_checkin/smoke_list.txt` |

## 6. Automation

Automate smoke cases **ATS-KM86-001/002/003/010/012** into the 26.3.1 KM device-support regression suite.

## 7. GUI

Timing Analyzer GUI plus RTL Viewer / Technology Map Viewer for supported KM86 devices (ATS-KM86-013/014).

## 8. Test Items

- No IE’s  
- Correct messages/logs  
- Functional Correctness  

## 9. Is or Is-Not

- **Is** — Section 5 fabric-only Advance Timing use cases, messaging, GUI, automation  
- **Is not** — QoR/Fmax; production timing closure; periphery I/O timing (QS-620400); Final/Preliminary Si-correlated validation  

## 10. Stakeholders

| Role | Name |
| --- | --- |
| Engineering Owner | Colin Ashworth |
| Validation Team | Gaurav Ajay Raj Singh |

## 11. References

1. [QS-31595](https://altera-corp.atlassian.net/browse/QS-31595)  
2. [QS-620400](https://altera-corp.atlassian.net/browse/QS-620400)  
3. [Quartus Device PLC](https://altera-corp.atlassian.net/wiki/spaces/swprocess/pages/139527789/Quartus+Device+PLC)  
4. [KM IDSB- Fabric Compilation Release Notes](https://altera-corp.atlassian.net/wiki/spaces/QuartusCompiler/pages/2005565798/KM+IDSB-+Fabric+Compilation+Release+Notes)  
5. Swarm: `depot/docs/validation/testplans/26.3.1/km/`  

**FD:** NA (KM-specific timing data does not change underlying Timing Analysis tools).
