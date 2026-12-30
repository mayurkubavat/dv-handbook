// dpi_export_open.c -- C->SV export function/task callbacks via standard
// C extern declarations, plus wide svBitVecVal, packed struct, and open
// array queries (IEEE 1800-2023 §35.5.6, §35.7, §35.8, Annex H.12).
#include <stdint.h>
#include "svdpi.h"
#ifdef __cplusplus
extern "C" {
#endif

extern int sv_cb_mul(int x);
extern int sv_wait_add(int x, int *res);

int c_invoke_fn(int x) { return sv_cb_mul(x) + 1; }
int c_invoke_task(int x, int *res) { return sv_wait_add(x, res); }

int c_check_wide_and_struct(const svBitVecVal *in128,
                            const svBitVecVal *pstruct) {
  int w_ok = (in128[0] == 0x11223344u) && (in128[1] == 0x55667788u) &&
             (in128[2] == 0x99AABBCCu) && (in128[3] == 0xDDEEFF00u);
  int s_ok = ((pstruct[0] & 0xFFFFu) == 0xA55Au);
  return w_ok && s_ok;
}

int c_sum_open_array(const svOpenArrayHandle h) {
  int lo = svLow(h, 1), hi = svHigh(h, 1), sum = 0;
  for (int i = lo; i <= hi; i++) {
    int *p = (int *)svGetArrElemPtr1(h, i);
    if (p) sum += *p;
  }
  return (svSize(h, 1) == 4) ? sum : -1;
}
#ifdef __cplusplus
}
#endif
