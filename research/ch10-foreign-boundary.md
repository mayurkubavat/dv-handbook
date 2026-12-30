# Research Note: Reference Models and the Foreign Boundary (Chapter 10)

- **Date:** 2026-12-29
- **Author:** Mayur Kubavat
- **Status:** done (initial IEEE 1800-2023 + tool audit complete; ready for Gate-1 outline)
- **Feeds:** Ch. 10 (*Reference Models and the Foreign Boundary*), Appendix E (*What runs where*)

---

## 1. Scope & Why the Foreign Boundary Matters

A testbench whose checker is written in the same language and style as the RTL risks sharing the designer's blind spots; conversely, golden reference models for crypto, compression, ISA execution, DMA address translation, or signal processing almost always already exist in C, C++, SystemC, or Python. IEEE Std 1800-2023 defines two standard foreign interfaces—the **Direct Programming Interface (DPI-C, Clause 35 and Annex I)** and the **Verilog Procedural Interface (VPI, Clauses 36–38 and Annex K)**—and IEEE Std 1666 defines **SystemC / TLM-2.0** for transaction-level and cycle-accurate C++ models (`[IEEE 1800-2023](https://standards.ieee.org/ieee/1800/7743/)`, `[dvhandbook DPI-C Bridge, 2026-01-19](https://dvhandbook.blogspot.com/2026/01/building-dpi-c-bridge-step-by-step.html)`).

Three recurring failure modes live at this boundary:
1. **Silent 4-state collapse (`X`/`Z` → `0`):** Passing a 4-state `logic` vector to a 2-state C `int` or Python `int` silently turns unknown bits into zeros unless the interface uses 4-state `svLogicVecVal` (`aval`/`bval`) or an explicit X-guard (`[IEEE 1800-2023 Annex I]`, `[sv++ 1.13.1](https://github.com/mayurkubavat/svpp)`).
2. **State & lifetime bugs across C/SV:** Sharing C static globals across multiple DUT instances corrupts parallel scoreboards; IEEE 1800-2023 §35.5.5 provides opaque `chandle` pointers so each SV scoreboard owns an isolated C model instance, and `context` functions (`svGetScope` / `svPutUserData`) bind C calls to hierarchy instances (`[IEEE 1800-2023 §35.5.3–35.5.5]`).
3. **Scheduling & synchronization skew:** VPI (`cocotb`) and SystemC co-simulation cross simulator event queues; sampling in the wrong region (Active vs. ReadOnlySynch / NBA) introduces off-by-one-cycle false mismatches or delta-cycle races (`[IEEE 1800-2023 §36–38]`, `[svcc, arXiv:2611.31674](https://arxiv.org/abs/2611.31674)`, `[systemc-lp, arXiv:2611.36723](https://arxiv.org/abs/2611.36723)`).

---

## 2. IEEE 1800-2023 Clause 35 (DPI-C) & Annex I Requirements

Consulted directly from IEEE Std 1800-2023 (pp. 970–984 and Annex I, pp. 1280–1315):
- **Two layers (§35.3):** SystemVerilog layer (types, directions `input`/`output`/`inout`, `pure`, `context`, `import`, `export`) and foreign C layer (`svdpi.h` ABI).
- **Type mapping (§35.5.4, Table 35-1):** `byte` ↔ `char`/`int8_t` (signed!), `byte unsigned` ↔ `unsigned char`/`uint8_t`, `shortint` ↔ `short`, `int` ↔ `int`, `longint` ↔ `long long`, `real` ↔ `double`, `string` ↔ `const char*`, `chandle` ↔ `void*`.
- **Canonical vector layouts (§35.5.6.1, Annex I):**
  - 2-state packed vectors (`bit [N-1:0]`): `svBitVecVal` (`uint32_t` array, word 0 = LSB `[31:0]`).
  - 4-state packed vectors (`logic [N-1:0]`): `svLogicVecVal` (`struct { uint32_t aval; uint32_t bval; }`, encoding `0: a=0,b=0`, `1: a=1,b=0`, `Z: a=0,b=1`, `X: a=1,b=1`).
  - Scalar 4-state `logic`: `svLogic` (`sv_0 = 0`, `sv_1 = 1`, `sv_z = 2`, `sv_x = 3`).
- **Open arrays (§35.5.6.3, Annex I.12):** Unsized formal arrays (`input int a[]`) pass `svOpenArrayHandle` queried via `svLow`, `svHigh`, `svSize`, `svGetArrElemPtr1`.
- **`pure` vs `context` (§35.5.2–35.5.3):** `pure` imports have no side effects and cannot call VPI/DPI context routines or exported SV code; `context` imports establish `svGetScope()` and may call `export "DPI-C"` functions/tasks (§35.7–35.8).
- **Version string (Annex I §I.7):** `svDpiVersion()` is defined by `svdpi.h` to return `"1800-2005"` (or `"SV3.1a"`).

---

## 3. Measured Support & Tool Audit (`sv++ 1.13.1`, `svlang 0.10.4`, `informal 0.3.0`)

Measured on macOS on 2026-12-29 across 16 IEEE 1800-2023 Clause 35–38 probes:

- **`svlang 0.10.4`:** **14/14** Clause 35 DPI-C probes pass `svlang check`, strictly enforcing IEEE 1800-2023 §6.21 explicit `automatic`/`static` lifetime on initialized procedural locals.
- **`sv++` (`3be83d6`, `-sv_lib`, `sv++ cocotb`, `--xprop-warn-2state`):**
  - **16/16 Clause 35–38 probes PASS:** `pure` signed `int`, all scalar widths (`byte`/`byte unsigned`/`shortint`/`longint`/`real`), `input`/`output`/`inout`, `string` (in/out/return), `chandle` opaque state, 128-bit `svBitVecVal`, full 4-state `svLogicVecVal` (`aval`/`bval` round-trip for `0/1/X/Z`), scalar `svLogic`, packed `struct`, open arrays (`svLow`/`svHigh`/`svSize`/`svGetArrElemPtr1`), `context` `svGetScope`/`svGetNameFromScope`, `svDpiVersion()` returning `"1800-2005"` (Annex I §I.7), standard C `extern` calls to `export "DPI-C"` functions and time-consuming `export "DPI-C"` tasks, C identifier aliasing, `--xprop-warn-2state` `[XPROP-2STATE]` warnings on DPI-C 4-state→2-state truncation, and native `sv++ cocotb` (`cocotb 2.1.0` VPI).
- **`informal 0.3.1` (`5672bea`, `svlang 0.10.5` `ddb90457`):** Fails closed (`rc=1`, sound under D13) on RTL containing `import "DPI-C"` with an explicit diagnostic (`DPI-C import function '...' is not supported in RTL/formal lowering`).

---

## 4. Key Sources

- IEEE Std 1800-2023, Clauses 35–38 and Annexes I & K (`[@ieee1800-2023]`).
- `sv++` (`svpp 1.13.1`) simulator and `svpp_dpi`/`svpp_vpi`/`svpp_sc` internals (`[@svpp-tool]`).
- Mayur Kubavat, *`svcc`: SystemVerilog-to-SystemC RTL Compilation with C++17-Semantic Translation Validation*, arXiv:2611.31674 (`[@kubavat2026svcc]`).
- Mayur Kubavat, *Power-Aware Simulation and Formal Equivalence for Unmodified SystemC and SystemVerilog RTL*, arXiv:2611.36723 (`[@kubavat2026systemclp]`).
- Mayur Kubavat, *SCBench: Do Verification Tools Help Coding Agents Maintain Open SystemC Libraries?*, ICSE 2027 AGENT Workshop (`[@kubavat2027scbenchagent]`) and extended Elsevier JSS study (`[@kubavat2026scbenchjss]`).
- Mayur Kubavat, *Python-UVM Integration: Introduction & Building the DPI-C Bridge* and *SystemC Tutorial: The Generic Payload and Blocking Transport*, DV Handbook blog (`[@dvhandbook-python-uvm; @dvhandbook-dpic; @dvhandbook-systemc-tlm]`).
- cocotb 2.1.0 VPI documentation (`[@cocotb-docs]`).

## 5. Confidence Notes

- All 16 Clause 35–38 probes were executed directly on `sv++ 1.13.1`, `svlang 0.10.4`, and `informal 0.3.0` on 2026-12-29; full repro details are archived in `~/Silicon/vault/10-Projects/dv-handbook/ch10-tool-audit.md`.
- Verilator 5.052 vs `sv++ 1.13.1` DPI-C differential matrix (specifically `export "DPI-C"` and 4-state `svLogicVecVal` where Verilator is 2-state) will be measured by the chapter's `support-matrix` runner during drafting.
