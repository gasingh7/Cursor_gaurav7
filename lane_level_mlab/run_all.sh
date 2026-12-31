#!/usr/bin/env bash
# Run every lane-level MLAB test case
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
COMMON=(
  "$ROOT/common/mlab_alm_lutram.v"
  "$ROOT/common/mlab_alm_logic.v"
  "$ROOT/common/mlab_lane_lutram.v"
  "$ROOT/common/mlab_lane_logic.v"
  "$ROOT/common/mlab_mixed.v"
)

pass=0
fail=0

for tcdir in "$ROOT"/tc*/; do
  name="$(basename "$tcdir")"
  echo "-------- $name --------"
  out="$tcdir/sim.vvp"
  if ! iverilog -g2012 -o "$out" "${COMMON[@]}" "$tcdir/design.v" "$tcdir/tb.v"; then
    echo "COMPILE FAIL: $name"
    fail=$((fail+1))
    continue
  fi
  if vvp "$out"; then
    pass=$((pass+1))
  else
    echo "SIM FAIL: $name"
    fail=$((fail+1))
  fi
done

echo
echo "=============================="
echo " TOTAL: $pass suites PASS / $fail suites FAIL"
echo "=============================="
exit "$fail"
