# 1×3 Packet Router — RTL Design, Lint & ASIC Synthesis Flow

Synthesizable **1×3 Packet Router** designed in Verilog HDL and verified across the complete front-end ASIC design flow: functional verification (**ModelSim**), static RTL linting (**Synopsys VC SpyGlass**), and gate-level synthesis (**Synopsys Design Compiler**, `lsi_10k` library).

## Architecture Overview
The router routes variable-length packets (Header + 1–64 Payload Bytes + XOR Parity) from a single 8-bit input channel to one of three destination output ports using an **output-queued architecture** to prevent Head-of-Line (HoL) blocking:
* **`router_fifo` (×3):** 16×9 synchronous circular FIFOs featuring a **5-bit wrap-around MSB pointer** (`wptr[4:0]`, `rptr[4:0]`) to distinguish full/empty states without extra occupancy counter logic, plus single-cycle `soft_reset` flushing.
* **`router_fsm`:** 8-state Mealy/Moore controller managing packet decoding, `WAIT_TILL_EMPTY` arbitration, `FIFO_FULL_STATE` backpressure, and parity verification.
* **`router_register`:** Staging pipeline (`in_header`, `in_fifo`) and running XOR parity checker (`err`, `parity_done`).
* **`router_synch`:** Combinational zero-latency write-enable/full routing and per-channel 30-cycle receiver timeout counters (`soft_reset_0/1/2`).
* **`router_top`:** Structural top-level integration.

## Synthesis & PPA Summary (`router_top` @ 100 MHz)

| Metric | Result (`lsi_10k` Technology) |
| :--- | :--- |
| **Target Clock / Achieved $F_{\max}$** | **100 MHz** (`10.00 ns` period, `0.00 ns` setup slack — `MET`) |
| **Critical Path** | `FIFO_1/rptr_reg` → 16-entry memory read → `FIFO_1/counter_reg` (`9.10 ns`) |
| **Total Leaf Cells** | **1,336** (`582` D Flip-Flops + `754` Combinational Gates) |
| **Inferred Latches / Macros** | **0 Latches** / **0 RAM Macros** |
| **VC SpyGlass Lint** | **0 Errors** (`W444` & `STARC05-2.5.1.2` tri-state output waived per spec) |

## Repository Structure
* `rtl/` — Synthesizable Verilog modules (`router_fifo.v`, `router_synch.v`, `router_register.v`, `router_fsm.v`, `router_top.v`)
* `tb/` — Block-level and top-level testbenches
* `scripts/` — VC SpyGlass lint and Design Compiler synthesis Tcl scripts
* `reports/` — Lint, area, timing, and QoR signoff reports
