#!/usr/bin/env bash
# run_dpi_export_open.sh -- build dpi_export_open.c and run on sv++.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p build
SVPP_BIN="$HOME/Silicon/git/svpp/out/build/release/apps/svpp/svpp"
SVPP="${SVPP:-$([ -x "$SVPP_BIN" ] && echo "$SVPP_BIN" || echo svpp)}"
SVDPI_INC="${SVDPI_INC:-$HOME/Silicon/git/svpp/libs/svpp_dpi/include/svpp/dpi}"
EXT=$([ "$(uname -s)" = "Darwin" ] && echo dylib || echo so)
LDFLAG=""
[ "$(uname -s)" = "Darwin" ] && LDFLAG="-undefined dynamic_lookup"
cc -shared -fPIC -I"$SVDPI_INC" $LDFLAG dpi_export_open.c \
    -o "build/libdpi_export_open.$EXT"
"$SVPP" -sv_lib "build/libdpi_export_open.$EXT" --top tb_dpi_export_open \
    tb_dpi_export_open.sv
