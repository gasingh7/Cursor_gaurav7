#!/usr/bin/env bash
# Run KM MLAB wide LUT-RAM validation with Icarus Verilog
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="${ROOT}/sim/tb_km_mlab_wide_lutram.vvp"

iverilog -g2012 -o "${OUT}" \
  "${ROOT}/rtl/lutram_32x2.v" \
  "${ROOT}/rtl/lutram_16x4.v" \
  "${ROOT}/rtl/lutram_32x2_bank.v" \
  "${ROOT}/rtl/lutram_16x4_bank.v" \
  "${ROOT}/rtl/lutram_wide_wrapper.v" \
  "${ROOT}/tb/tb_km_mlab_wide_lutram.v"

vvp "${OUT}"
echo "Simulation finished OK"
