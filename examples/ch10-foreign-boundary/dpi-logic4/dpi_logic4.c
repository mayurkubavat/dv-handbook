// dpi_logic4.c -- 4-state svLogicVecVal (aval/bval) and scalar svLogic
// crossing beside a 2-state int import that exposes X->0 collapse.
#include <stdint.h>
#include <stdio.h>
#include "svdpi.h"
#ifdef __cplusplus
extern "C" {
#endif

int dpi_2state_add1(int x) { return x + 1; }

// IEEE 1800-2023 §38.15 & Annex I: 0:(0,0) 1:(1,0) Z:(0,1) X:(1,1).
// Input 8'b10xz_01zx => aval=0xA5, bval=0x33.
int dpi_logic4_roundtrip(const svLogicVecVal *in8, svLogicVecVal *out8) {
  uint32_t a = in8[0].aval & 0xFFu;
  uint32_t b = in8[0].bval & 0xFFu;
  printf("c received logic[7:0] : aval=0x%02x bval=0x%02x\n", a, b);
  // Return 8'bxz10_xz01 => aval=0xA9, bval=0xCC.
  out8[0].aval = 0xA9u;
  out8[0].bval = 0xCCu;
  return (a == 0xA5u) && (b == 0x33u);
}

int dpi_scalar_logic(svLogic v0, svLogic v1, svLogic vz, svLogic vx,
                     svLogic *out_z) {
  *out_z = sv_z;
  return (v0 == sv_0) && (v1 == sv_1) && (vz == sv_z) && (vx == sv_x);
}
#ifdef __cplusplus
}
#endif
