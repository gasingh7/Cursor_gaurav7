# ATS-KM86-008 — Unsupported DSP modes messaging

**Type:** Negative / messaging validation  
**Priority:** P1

## Intent

Exercise unsupported KM DSP modes called out for IDSB-:

- DSP 18x18 **sumof4**
- DSP 18x18 **sumof4 FIR**

## How to run

1. Prefer configuring official DSP IP / atom in **sumof4** mode when available.
2. If IP is unavailable, compile `ats_km86_008_unsupported_dsp_messaging.v` as a stand-in four-product chain.
3. Capture compile / Timing Analyzer messages.

## Pass

Clear error or warning that timing/simulation are not guaranteed (or mode blocked). No IE preferred.
