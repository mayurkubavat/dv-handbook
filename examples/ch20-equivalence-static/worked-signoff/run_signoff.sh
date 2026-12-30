#!/usr/bin/env bash
# run_signoff.sh -- run svlang lint (if present) + 5 informal sign-off
# apps on subsys_spec and subsys_opt.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p build/informal

if command -v svlang >/dev/null 2>&1; then
  lint_cnt=$(svlang lint --no-cache subsys_spec.sv subsys_opt.sv 2>&1 \
    | grep -cE '\[(ERROR|WARNING)\]' || true)
  echo "=== 0. svlang lint: $lint_cnt findings ==="
  [[ $lint_cnt -eq 0 ]]
else
  echo "=== 0. svlang lint: skipped (svlang not on PATH) ==="
fi

out=$(informal shell --workdir build/informal signoff.tcl 2>&1)
RULE="----------------------------------------------------------------------"
clean=$(printf '%s\n' "$out" \
  | grep -vE '^informal: svlang: the design has no assertions' \
  | sed -E "s/ in [0-9]+\.[0-9]+ s//g; s/ [0-9]+\.[0-9]+ s//g;
            s# \[trace: [^]]+\]##g; s/informal-[a-z0-9-]+/engine/g;
            s/^-{60,}$/$RULE/; s/engine +/engine  /g;
            s/ {2,}/  /g; s/ +$//" \
  | awk '
      /^CSR formal verification report/ { skip_csr=1; next }
      /^=== / { skip_csr=0 }
      !skip_csr { print }
    ' \
  | fold -s -w 78 | sed 's/ *$//')
printf '%s\n' "$clean"

xp_ok=$(printf '%s\n' "$clean" \
  | grep -cE '^subsys_spec\.out_data.*proven' || true)
csr_ok=$(printf '%s\n' "$clean" | grep -cE '^CSR::.*proven' || true)
conn_ok=$(printf '%s\n' "$clean" | grep -cE '^Connectivity::.*proven' || true)
sec_ok=$(printf '%s\n' "$clean" | grep -cE '^sec_out_.*proven' || true)
if [[ $xp_ok -eq 1 && $csr_ok -eq 13 && $conn_ok -eq 2 && $sec_ok -eq 4 ]]; then
  echo "verdict: sign-off clean (xprop=1/1 csr=13/13 conn=2/2 sec=4/4)"
else
  echo "verdict: counts xp=$xp_ok csr=$csr_ok conn=$conn_ok sec=$sec_ok"
  exit 1
fi
