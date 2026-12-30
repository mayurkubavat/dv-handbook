// fifo_ref.c -- C golden reference model for a parameterized sync FIFO.
// Exposes both a broken static-global version (corrupted when two DUTs
// share one library) and an isolated chandle version, plus IEEE 1800
// context scope and svDpiVersion() queries.
#include <stdint.h>
#include <stdlib.h>
#include <stdio.h>
#include "svdpi.h"
#ifdef __cplusplus
extern "C" {
#endif

// Anti-pattern: one file-scope queue shared by every caller.
static uint8_t g_mem[64];
static int g_head = 0, g_tail = 0, g_cnt = 0;

void global_reset(void) { g_head = g_tail = g_cnt = 0; }
void global_push(uint8_t v) {
  if (g_cnt < 64) { g_mem[g_tail] = v; g_tail = (g_tail + 1) & 63; g_cnt++; }
}
uint8_t global_pop(void) {
  if (g_cnt == 0) return 0;
  uint8_t v = g_mem[g_head]; g_head = (g_head + 1) & 63; g_cnt--;
  return v;
}

// Clean pattern: per-instance heap struct behind an opaque chandle.
typedef struct {
  uint8_t *buf;
  int depth, head, tail, cnt;
} fifo_model_t;

void *fifo_create(int depth) {
  if (depth <= 0) return NULL;
  fifo_model_t *m = (fifo_model_t *)calloc(1, sizeof(fifo_model_t));
  if (!m) return NULL;
  m->buf = (uint8_t *)calloc((size_t)depth, sizeof(uint8_t));
  if (!m->buf) { free(m); return NULL; }
  m->depth = depth;
  return (void *)m;
}

void fifo_destroy(void *h) {
  fifo_model_t *m = (fifo_model_t *)h;
  if (m) { free(m->buf); free(m); }
}

int fifo_push(void *h, uint8_t v) {
  fifo_model_t *m = (fifo_model_t *)h;
  if (!m || m->cnt >= m->depth) return 0;
  m->buf[m->tail] = v;
  m->tail = (m->tail + 1) % m->depth;
  m->cnt++;
  return 1;
}

int fifo_pop(void *h, uint8_t *out) {
  fifo_model_t *m = (fifo_model_t *)h;
  if (!m || !out || m->cnt <= 0) return 0;
  *out = m->buf[m->head];
  m->head = (m->head + 1) % m->depth;
  m->cnt--;
  return 1;
}

int fifo_count(void *h) {
  fifo_model_t *m = (fifo_model_t *)h;
  return m ? m->cnt : -1;
}

int fifo_context_info(const char **scope_out, const char **ver_out) {
  svScope sc = svGetScope();
  *scope_out = sc ? svGetNameFromScope(sc) : "(null)";
  *ver_out   = svDpiVersion();
  return sc != NULL;
}
#ifdef __cplusplus
}
#endif
