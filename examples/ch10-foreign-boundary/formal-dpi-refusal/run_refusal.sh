#!/usr/bin/env bash
# run_refusal.sh -- run informal lower on dpi_in_rtl.sv and verify it
# refuses DPI-C explicitly with a non-zero exit status.
set -uo pipefail
cd "$(dirname "$0")"
mkdir -p build
out=$(informal lower --top dpi_in_rtl dpi_in_rtl.sv 2>&1)
rc=$?
printf '%s\n' "$out" | sed "s|$(pwd)/||g" | fold -s -w 78 | sed 's/ *$//'
echo "informal exit status: $rc"
if [[ $rc -ne 0 ]] && printf '%s' "$out" \
     | grep -q "DPI-C import function 'c_fn' is not supported"; then
  echo "verdict: formal lowering failed closed on DPI-C import"
  exit 0
fi
echo "verdict: unexpected formal lowering outcome"
exit 1
