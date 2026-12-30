#!/usr/bin/env bash
# run_conn.sh -- run check_conn on conn_fabric.sv + conn.csv.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p build/informal
out=$(informal shell --workdir build/informal conn.tcl 2>&1)
clean=$(printf '%s\n' "$out" \
  | sed -E 's/ in [0-9]+\.[0-9]+ s//g; s/ [0-9]+\.[0-9]+ s//g;
            s/informal-[a-z0-9-]+/engine/g; s/engine +/engine  /g;
            s/ {2,}/  /g; s/ +$//' \
  | fold -s -w 78 | sed 's/ *$//')
printf '%s\n' "$clean"
p_cnt=$(printf '%s\n' "$clean" | grep -cE '^Connectivity::.*proven' || true)
c_cnt=$(printf '%s\n' "$clean" | grep -cE '^Connectivity::c_bug.*cex' || true)
if [[ $p_cnt -eq 4 && $c_cnt -eq 1 ]]; then
  echo "verdict: check_conn proved 4 valid paths and caught c_bug"
else
  echo "verdict: unexpected check_conn counts: proven=$p_cnt cex=$c_cnt"
  exit 1
fi
