#!/usr/bin/env bash
# run_lec.sh -- run combinational LEC examples on informal.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p build/informal
out=$(informal shell --workdir build/informal lec.tcl 2>&1)
RULE="----------------------------------------------------------------------"
clean=$(printf '%s\n' "$out" \
  | sed -E "s/ in [0-9]+\.[0-9]+ s//g; s/[0-9]+\.[0-9]+ s //g;
            s# \[trace: [^]]+\]##g; s/informal-[a-z0-9-]+/engine/g;
            s/^-{60,}$/$RULE/; s/engine +/engine  /g;
            s/ {2,}/  /g; s/ +$//" \
  | fold -s -w 78 | sed 's/ *$//')
printf '%s\n' "$clean"
if printf '%s\n' "$clean" | grep -q 'lec_out_sum.*proven' \
   && printf '%s\n' "$clean" | grep -q 'lec_out_y.*cex' \
   && printf '%s\n' "$clean" | grep -q 'lec_out_y.*proven'; then
  echo "verdict: LEC proves CLA and exposes x_mode free vs gold_zero"
else
  echo "verdict: unexpected LEC result"
  exit 1
fi
