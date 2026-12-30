// dpi_basics.c -- IEEE 1800-2023 Clause 35 scalar widths, directions,
// strings, and C identifier aliasing.
#include <stdint.h>
#include <stdio.h>
#ifdef __cplusplus
extern "C" {
#endif

int dpi_add(int a, int b) { return a + b; }

int dpi_check_widths(int8_t b, uint8_t bu, int16_t s,
                     int64_t l, uint64_t lu, double r) {
  return (b == -128) && (bu == 255) && (s == -32000) &&
         (l == -1000000000000LL) &&
         (lu == 0xFEDCBA9876543210ULL) &&
         (r > 3.14158 && r < 3.14160);
}

void dpi_scale(int x, int *tripled, int *accum) {
  *tripled = x * 3;
  *accum   = *accum + x;
}

const char *dpi_tag(const char *in_s, const char **out_s) {
  static char buf[64];
  snprintf(buf, sizeof(buf), "c:%s", in_s ? in_s : "");
  *out_s = "ack";
  return buf;
}

int c_mul7(int x) { return x * 7; }
#ifdef __cplusplus
}
#endif
