| Construct | sv++ 1.14.0 | Verilator 5.054 | Icarus 13.0 |
|---|---|---|---|
| `import "DPI-C" pure function` (signed `int`) | runs | runs | no build |
| scalar widths (`byte`, `shortint`, `longint`, `real`) | runs | runs | no build |
| argument directions (`input`, `output`, `inout`) | runs | runs | no build |
| `string` input, output, and return value | runs | runs | no build |
| `chandle` opaque C state across calls | runs | runs | no build |
| wide 2-state vector `bit [127:0]` (`svBitVecVal`) | runs | runs | no build |
| 4-state vector `logic [7:0]` (`svLogicVecVal` `X`/`Z`) | runs | wrong | no build |
| 4-state scalar `logic` (`sv_0`/`sv_1`/`sv_z`/`sv_x`) | runs | no build | no build |
| packed struct argument (`struct packed`) | runs | runs | no build |
| unsized open array (`svOpenArrayHandle`) | runs | runs | no build |
| `context` `svGetScope()` and `svDpiVersion()` (`1800-2005`) | runs | runs | no build |
| `export "DPI-C" function` via C `extern` | runs | runs | no build |
| `export "DPI-C" task` advancing time (`#10`) | runs | no build | no build |
| C identifier aliasing (`import "DPI-C" c_id = ...`) | runs | runs | no build |

: Measured IEEE 1800-2023 Clause 35 DPI-C support across three open simulators (14 self-checking probes). sv++ passes 14 of 14, Verilator 5.054 passes 11 of 14, and Icarus 13.0 passes 0 of 14 (no DPI-C support). Regenerated from the probes on every run. {#tbl-ch10-support}
