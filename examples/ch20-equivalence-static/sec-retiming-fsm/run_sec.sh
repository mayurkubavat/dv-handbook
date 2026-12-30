#!/usr/bin/env bash
# run_sec.sh -- run retiming and FSM state-recoding SEC on informal.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p build/informal
out=$(informal shell --workdir build/informal sec.tcl 2>&1)
RULE="----------------------------------------------------------------------"
clean=$(printf '%s\n' "$out" \
  | sed -E "s/ in [0-9]+\.[0-9]+ s//g; s/[0-9]+\.[0-9]+ s //g;
            s# \[trace: [^]]+\]##g; s/informal-[a-z0-9-]+/engine/g;
            s/^-{60,}$/$RULE/; s/engine +/engine  /g;
            s/ {2,}/  /g; s/ +$//" \
  | fold -s -w 78 | sed 's/ *$//')
printf '%s\n' "$clean"
if printf '%s\n' "$clean" | grep -q 'sec_out_y.*cex.*depth 2' \
   && printf '%s\n' "$clean" | grep -q 'sec_out_y.*proven.*+1 cyc' \
   && printf '%s\n' "$clean" | grep -q 'sec_out_busy.*proven' \
   && printf '%s\n' "$clean" | grep -q 'sec_out_valid.*proven'; then
  echo "verdict: SEC catches naive reset and proves retimed + FSM"
else
  echo "verdict: unexpected SEC result"
  exit 1
fi
