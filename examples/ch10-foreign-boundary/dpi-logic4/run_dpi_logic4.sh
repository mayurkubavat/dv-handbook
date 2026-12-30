#!/usr/bin/env bash
# run_dpi_logic4.sh -- build dpi_logic4.c and run with --xprop-warn-2state.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p build
SVPP_BIN="$HOME/Silicon/git/svpp/out/build/release/apps/svpp/svpp"
SVPP="${SVPP:-$([ -x "$SVPP_BIN" ] && echo "$SVPP_BIN" || echo svpp)}"
SVDPI_INC="${SVDPI_INC:-$HOME/Silicon/git/svpp/libs/svpp_dpi/include/svpp/dpi}"
EXT=$([ "$(uname -s)" = "Darwin" ] && echo dylib || echo so)
LDFLAG=""
[ "$(uname -s)" = "Darwin" ] && LDFLAG="-undefined dynamic_lookup"
cc -shared -fPIC -I"$SVDPI_INC" $LDFLAG dpi_logic4.c \
    -o "build/libdpi_logic4.$EXT"
"$SVPP" --xprop-warn-2state -sv_lib "build/libdpi_logic4.$EXT" \
    --top tb_dpi_logic4 tb_dpi_logic4.sv | fold -s -w 78 | sed 's/ *$//'
