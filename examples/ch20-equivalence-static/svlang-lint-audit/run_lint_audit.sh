#!/usr/bin/env bash
# run_lint_audit.sh -- run svlang lint on bad_block.sv and good_block.sv
# and print a compact, deterministic rule summary.
set -uo pipefail
cd "$(dirname "$0")"

bad_out=$(svlang lint --no-cache bad_block.sv 2>&1)
bad_rc=$?
echo "bad_block.sv findings:"
FMT='s#^.*/bad_block\.sv:([0-9]+):[0-9]+: (\[(ERROR|WARNING)\] [^:]+):.*#'
FMT="${FMT}  line \\1: \\2#"
printf '%s\n' "$bad_out" \
  | grep -E '\[(ERROR|WARNING)\]' \
  | sed -E "$FMT" \
  | sort -t' ' -k3,3

good_out=$(svlang lint --no-cache good_block.sv 2>&1)
good_rc=$?
good_cnt=$(printf '%s\n' "$good_out" | grep -cE '\[(ERROR|WARNING)\]' || true)
echo "good_block.sv findings: $good_cnt"

for r in RTL-CDC-001 RTL-SYN-002 RTL-FSM-001 RTL-FSM-002 RTL-FSM-003 \
         RTL-DAT-002 RTL-DAT-003 RTL-DAT-007 RTL-DAT-009; do
  if ! printf '%s' "$bad_out" | grep -q "$r"; then
    echo "missing expected rule: $r"
    exit 1
  fi
done
if [[ $bad_rc -eq 0 || $good_rc -ne 0 || $good_cnt -ne 0 ]]; then
  echo "unexpected lint exit codes: bad=$bad_rc good=$good_rc"
  exit 1
fi
echo "verdict: svlang lint caught 9 RTL rules on bad_block, 0 on good"
