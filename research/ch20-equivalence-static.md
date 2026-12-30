# Research Note: Equivalence, Structural and Static Verification (Chapter 20)

- **Date:** 2026-12-29
- **Author:** Mayur Kubavat
- **Status:** done (primary literature verified + live tool audit on `svlang 0.10.4` and `informal 0.3.1` complete)
- **Feeds:** Ch. 20 (*Equivalence, Structural and Static Verification*)

---

## 1. Scope & Why Static and Formal-App Verification Matters

Simulation checks sampled traces; general Formal Property Verification (@sec-ch18, @sec-ch19) requires writing and maintaining custom SVA specifications. Between those two sit **static analysis** (lint, structural CDC/RDC, FSM reachability/deadlock, formal setup audits) and **specification-driven Formal Apps** (combinational/sequential equivalence, exact 2-copy X-propagation, connectivity, and CSR/register verification). Each replaces ad-hoc testbench code with an exhaustive mathematical or structural check driven by a compact specification (RTL grammar rules, a reference RTL module, a connectivity CSV, or a register HJSON spec).

---

## 2. Primary Literature & Standards

- **IEEE Std 1800-2023** (`[@ieee1800-2023]`):
  - §6.11: 2-state vs. 4-state integral types (`logic` vs. `bit`/`int`), silent `X`/`Z` → `0` coercion on 4-state-to-2-state assignment.
  - §11.4.5 & §11.4.6: Logical equality (`==`, `!=`) yields `x` against unknown operands (false in conditionals), versus case equality (`===`, `!==`) and wildcard equality (`==?`, `!=?`).
  - §12.4: Conditional `if-else` treats `x`/`z` conditions as false (the root of RTL simulation X-optimism).
  - §12.5.1: `casex` treats both literal and dynamic `x`/`z` bits as don't-care wildcards (`casez` treats `z`/`?`).
- **X-propagation:** Mike Turpin, *The Dangers of Living with an X (bugs hidden in your Verilog)* (`[@turpin2003x]`), documenting RTL X-optimism vs. gate-level X-pessimism. Exact 2-copy self-composition (`informal check_xprop`) resolves both by checking whether two copies with identical known inputs and independent Boolean copies of every X source can diverge (`[@kubavat2026informal; @informal-tool]`).
- **Combinational & Sequential Equivalence Checking:**
  - Andreas Kuehlmann and Florian Krohm, *Equivalence Checking Using Cuts and Heaps*, DAC 1997 (`[@kuehlmann1997cuts]`), introducing miter-based combinational equivalence with structural cut-points and SAT/BDD sweeping.
  - Carl Pixley, *A Theory and Implementation of Sequential Hardware Equivalence*, IEEE TCAD 11(12), 1992 (`[@pixley1992sec]`), defining sequential hardware equivalence across arbitrary state encodings and reset sequences.
  - Charles E. Leiserson and James B. Saxe, *Retiming Synchronous Circuitry*, Algorithmica 6(1), 1991 (`[@leiserson1991retiming]`), establishing synchronous register retiming and equivalent initial-state computation.
- **CDC & Structural Analysis:** Clifford E. Cummings (`[@cummings2008cdc]`), Guillaume Plassan (`[@plassan2018cdc]`), and `svlang`/`svlang-lint` (`[@kubavat2026svlangsdk; @kubavat2026svlangase; @dvhandbook-svlang]`).
- **Formal Connectivity & CSR Verification:** OpenTitan formal methodology (`[@opentitan-formal-readme; @opentitan-comportability]`) and `informal` Formal Apps (`[@kubavat2026informal; @informal-tool]`).
- **Translation-Validated & Power-Aware Equivalence:** `svcc` (`[@kubavat2026svcc]`) and `systemc-lp` (`[@kubavat2026systemclp]`).

---

## 3. Measured Capabilities & Tool Audit (`svlang 0.10.4`, `informal 0.3.1`)

Measured live on macOS on 2026-12-29 (full audit archived in `~/Silicon/vault/10-Projects/dv-handbook/ch20-tool-audit.md`):

- **`svlang 0.10.4` (`svlang lint`):** Fires accurately on `RTL-CDC-001` (multi-bit unsynchronized CDC), `RTL-SYN-002` (partial async reset in `always_ff`), `RTL-FSM-001`/`002`/`003` (non-exhaustive enum case, unreachable state, deadlock state), `RTL-DAT-002` (`casex`), `RTL-DAT-003` (`== 8'hxx`), `RTL-DAT-007`/`009` (4-state to 2-state RTL assignments/ports), and `SVL-COR-008` (identical branches).
  - *Audit finding #1:* `RTL-DAT-002` diagnostic text cites `IEEE 1800 § 12.5.3` (`unique-case`) instead of `§ 12.5.1` (*Case statement with do-not-cares*). Chapter prose cites `§ 12.5.1` accurately and notes the lint rule by its rule ID (`RTL-DAT-002`).
- **`informal 0.3.1` Formal Apps (via `informal shell <script.tcl>`):**
  - `check_fv_setup`: reports clocks, reset, reset-less flop count (`SETUP-RESETLESS-FLOPS`), undriven nets, black boxes, cut points, abstractions, and helper assumes.
  - `check_xprop`: exact 2-copy self-composition catches unqualified unreset `data_q` (`cex` at depth 1, 0.04 s), proves `-cond valid_q` (`proven`, 0.03 s), and proves reconvergent mux `unreset_sel ? x : x` X-clean (`proven`, 0.04 s).
  - `check_sec`: proves combinational LEC (`-lec`, 0.03 s), catches naive retiming reset bug at depth 2 (`-latency 1`, 0.04 s), proves retimed reset equivalent (`-latency 1`, 0.02 s), proves binary vs. one-hot FSM equivalence with zero manual state mapping (0.04 s), and contrasts `-x_mode free` (`cex`, 0.01 s) vs. `-x_mode gold_zero` (`proven`, 0.03 s).
  - `check_conn`: proves direct, conditional mux, and 1-cycle pipelined CSV connections (`[non-vacuous]`, 0.01 s) and catches rotated-bit bug at depth 1 (0.00 s).
  - `check_csr`: proves 13/13 auto-generated CSR assertions (`reset`, `read`, `access`, `lock`, `no_alias`) from OpenTitan HJSON (`regwidth: "32"`) `[non-vacuous]` in 0.01 s each.
  - *Audit finding #2:* Piping multi-line Tcl into `informal shell` stdin hangs; passing a script file (`informal shell script.tcl`, as `examples/mk/informal.mk` already does) completes cleanly in milliseconds.

---

## 4. Planned Example Suite

1. `examples/ch20-equivalence-static/svlang-lint-audit/` (`REQUIRES := svlang`): static lint + structural CDC/FSM/reset/X-safety audit (`bad_block.sv` vs `good_block.sv`).
2. `examples/ch20-equivalence-static/xprop-2copy/` (`REQUIRES := informal`): `check_fv_setup` + `check_xprop` unqualified vs `-cond` vs reconvergent mux.
3. `examples/ch20-equivalence-static/lec-cla/` (`REQUIRES := informal`): `check_sec -lec` carry-lookahead vs `+`, plus `-x_mode free` vs `gold_zero`.
4. `examples/ch20-equivalence-static/sec-retiming-fsm/` (`REQUIRES := informal`): `check_sec` pipelined retiming (`-latency 1`, naive reset bug vs retimed reset) + binary vs one-hot FSM recoding.
5. `examples/ch20-equivalence-static/formal-connectivity/` (`REQUIRES := informal`): `check_conn` direct, muxed, pipelined, and rotated-bit wiring bug.
6. `examples/ch20-equivalence-static/formal-csr/` (`REQUIRES := informal`): `check_csr` from OpenTitan HJSON (buggy W1C caught vs 13/13 proven clean).
7. `examples/ch20-equivalence-static/worked-signoff/` (`REQUIRES := informal`): end-to-end static & formal sign-off on a CSR-controlled pipelined subsystem (`check_fv_setup`, `check_xprop`, `check_csr`, `check_conn`, `check_sec -latency 1`).
