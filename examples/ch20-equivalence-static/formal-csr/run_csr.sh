#!/usr/bin/env bash
# run_csr.sh -- run check_csr on buggy vs fixed CSR banks.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p build/informal
out=$(informal shell --workdir build/informal csr.tcl 2>&1)
clean=$(printf '%s\n' "$out" \
  | sed -E 's/ in [0-9]+\.[0-9]+ s//g; s/ [0-9]+\.[0-9]+ s//g;
            s/informal-[a-z0-9-]+/engine/g; s/engine +/engine  /g;
            s/ {2,}/  /g; s/ +$//' \
  | awk '
      /^CSR formal verification report/ { skip=1; next }
      /^=== / { skip=0 }
      !skip { print }
    ' \
  | fold -s -w 78 | sed 's/ *$//')
printf '%s\n' "$clean"
bug_cex=$(printf '%s\n' "$clean" \
  | awk '/=== 1\./,/=== 2\./' | grep -cE '^CSR::csr_status_flag_access.*cex' \
  || true)
fix_ok=$(printf '%s\n' "$clean" \
  | awk '/=== 2\./,0' | grep -cE '^CSR::.*proven' || true)
if [[ $bug_cex -eq 1 && $fix_ok -eq 13 ]]; then
  echo "verdict: check_csr caught W1C bug and proved 13/13 clean"
else
  echo "verdict: unexpected check_csr counts: bug_cex=$bug_cex fix_ok=$fix_ok"
  exit 1
fi
