# Verilog designs for ATS-KM86 Advance Timing validation

RTL suite mapped 1:1 to the 26.3.1 test plan  
`docs/testplans/26.3.1/km/Test_Plan_26.3.1_Advance_Timing_Support_for_KM86.md`  
LZ: [QS-31595](https://altera-corp.atlassian.net/browse/QS-31595) (fabric-only Advance Timing).

## Naming

| Folder / top module | Test plan name |
| --- | --- |
| `ATS-KM86-001_device_selectable` / `ats_km86_001_device_selectable` | KM86 selectable with Advance timing model |
| `ATS-KM86-002_fabric_compile` / `ats_km86_002_fabric_compile` | Full fabric compile reaches Timing Analyzer |
| `ATS-KM86-003_report_timing_r2r` / `ats_km86_003_report_timing_r2r` | report_timing on fabric R2R paths |
| `ATS-KM86-004_report_clocks` / `ats_km86_004_report_clocks` | report_clocks / clock network summary |
| `ATS-KM86-005_multi_corner` / `ats_km86_005_multi_corner` | Multi-corner Advance models |
| `ATS-KM86-006_fabric_memory` / `ats_km86_006_fabric_memory` | Fabric memory timing arcs |
| `ATS-KM86-007_fabric_dsp_supported` / `ats_km86_007_fabric_dsp_supported` | Fabric DSP timing arcs (supported) |
| `ATS-KM86-008_unsupported_dsp_messaging` / `ats_km86_008_unsupported_dsp_messaging` | Unsupported DSP modes messaging *(negative)* |
| `ATS-KM86-009_wide_lutram_blocked` / `ats_km86_009_wide_lutram_blocked` | Wide LUTRAM blocked messaging *(negative)* |
| `ATS-KM86-010_advance_flag_check` / `ats_km86_010_advance_flag_check` | Advance flag not Preliminary/Final |
| `ATS-KM86-011_advance_messages` / `ats_km86_011_advance_messages` | Correct Advance informational messages |
| `ATS-KM86-012_no_ie_suite` / `ats_km86_012_no_ie_suite` | No Internal Errors across fabric suite |
| `ATS-KM86-013_timing_analyzer_gui` / `ats_km86_013_timing_analyzer_gui` | Timing Analyzer GUI reports |
| `ATS-KM86-014_rtl_tech_viewer` / `ats_km86_014_rtl_tech_viewer` | RTL / Technology Map Viewer |
| `ATS-KM86-015_sdc_constraints` / `ats_km86_015_sdc_constraints` | SDC constraints on fabric paths |
| `ATS-KM86-016_periphery_out_of_scope` / `ats_km86_016_periphery_out_of_scope` | Periphery timing out of scope *(negative)* |
| `ATS-KM86-017_virtual_device_smoke` / `ats_km86_017_virtual_device_smoke` | Virtual device KM86 timing smoke |
| `ATS-KM86-018_regression_checkin` | Regression check-in (smoke list) |

## How to use in Quartus Prime 26.3.1

1. Create a project targeting a **KM86** OPN (lead e.g. `A27F031*`, or Virtual e.g. `A27F027*` for ATS-KM86-017).
2. Add the case top `.v` plus any needed files from `common/` (`ats_km86_pipe_logic.v`, `ats_km86_clk_divider.v`).
3. Add the matching `.sdc` (for ATS-KM86-015 use `_good.sdc` then `_bad.sdc`).
4. Run Analysis & Synthesis → Fitter → Timing Analyzer.
5. Judge pass/fail per the test plan (no IE, Advance flag, reports/messages) — **not QoR**.

## Shared helpers

- `common/ats_km86_pipe_logic.v`
- `common/ats_km86_clk_divider.v`
- `common/ats_km86_common.sdc`
- `filelist.f` — full RTL inventory

## Regression smoke (ATS-KM86-018)

See `ATS-KM86-018_regression_checkin/smoke_list.txt` for ATS-KM86-001/002/003/010/012.
