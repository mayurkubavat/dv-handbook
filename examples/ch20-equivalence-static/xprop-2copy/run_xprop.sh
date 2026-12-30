#!/usr/bin/env bash
# run_xprop.sh -- run xprop.tcl on informal and normalize timings/paths.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p build/informal
out=$(informal shell --workdir build/informal xprop.tcl 2>&1)
RULE="----------------------------------------------------------------------"
clean=$(printf '%s\n' "$out" \
  | grep -vE '^informal: svlang: the design has no assertions' \
  | sed -E "s/ in [0-9]+\.[0-9]+ s//g; s/[0-9]+\.[0-9]+ s //g;
            s# \[trace: [^]]+\]##g; s/informal-[a-z0-9-]+/engine/g;
            s/^-{60,}$/$RULE/; s/engine +/engine  /g;
            s/ {2,}/  /g; s/ +$//" \
  | fold -s -w 78 | sed 's/ *$//')
printf '%s\n' "$clean"
if printf '%s\n' "$clean" | grep -q 'xprop_dut\.data_q.*cex' \
   && printf '%s\n' "$clean" | grep -q 'xprop_dut\.data_q.*proven.*X-clean' \
   && printf '%s\n' "$clean" | grep -q 'mux_safe.*proven.*X-clean'; then
  echo "verdict: check_xprop catches unguarded X and clears safe paths"
else
  echo "verdict: unexpected check_xprop result"
  exit 1
fi
