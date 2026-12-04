# 1×3 Packet Router — RTL Design, Lint & ASIC Synthesis Flow

Synthesizable **1×3 Packet Router** designed in Verilog HDL and verified across the complete front-end ASIC design flow: functional verification (**ModelSim**), static RTL linting (**Synopsys VC SpyGlass**), and gate-level synthesis (**Synopsys Design Compiler**, `lsi_10k` library).

## Architecture Overview
The router routes variable-length packets (Header + 1–64 Payload Bytes + XOR Parity) from a single 8-bit input channel to one of three destination output ports using an **output-queued architecture** to eliminate Head-of-Line (HoL) blocking:
* **`router_fifo` (×3):** Circular FIFOs featuring a **5-bit wrap-around MSB pointer** (`wptr[4:0]`, `rptr[4:0]`) to distinguish full/empty states without extra occupancy counter logic, single-cycle `soft_reset` flushing, and a **1-stage registered memory read prefetch (`mem_read_reg`)** to decouple array read muxing from packet-length counter arithmetic.
* **`router_fsm`:** 8-state Mealy/Moore controller managing packet decoding, `WAIT_TILL_EMPTY` arbitration, `FIFO_FULL_STATE` backpressure, and parity verification.
* **`router_register`:** Staging pipeline (`in_header`, `in_fifo`) and running XOR parity checker (`err`, `parity_done`).
* **`router_synch`:** Combinational zero-latency write-enable/full routing and per-channel 30-cycle receiver timeout counters (`soft_reset_0/1/2`).
* **`router_top`:** Structural top-level integration.

## Synthesis & PPA Optimization (`router_top` — v1 Baseline vs. v2 Pipelined Read)

In **v1**, static timing analysis revealed a `9.10 ns` critical path from `FIFO/rptr_reg` through the 16-entry memory read mux directly into the `+1` packet-length counter (`100.0 MHz` max frequency). In **v2**, inserting a 1-stage read prefetch register (`mem_read_reg` + `pipe_valid`) eliminated the FIFO read-to-counter bottleneck, shifting the critical path to `FSM/state_reg` → `SYNCH` → `FIFO/mem_reg` (`9.19 ns` total cycle) and increasing $F_{\max}$ to **108.8 MHz**.

| Metric | v1 Baseline (Unpipelined Read) | v2 Optimized (Registered Read) | Trade-Off / Impact |
| :--- | :---: | :---: | :--- |
| **Critical Path Delay ($T_{\min}$)** | `10.00 ns` (`9.10 ns` data + `0.90 ns` setup) | **`9.19 ns`** (`8.39 ns` data + `0.80 ns` setup) | **8.1% shorter** critical path |
| **Max Clock Frequency ($F_{\max}$)** | `100.0 MHz` (`800 Mbps`) | **`108.8 MHz`** (`870.4 Mbps`) | **+8.8% higher throughput** |
| **Critical Path Bottleneck** | `FIFO_1/rptr_reg` → `mem` mux → `counter_reg` | `FSM/state_reg` → `SYNCH\` → `FIFO_0/mem_reg` | Eliminated FIFO read bottleneck |
| **Sequential Cells (Flip-Flops)** | `582` | **`592`** (`+10` FFs across 3 FIFOs) | Added `mem_read_reg[8:0]` + `pipe_valid` |
| **Total Leaf Cells** | `1,336` | **`2,454`** | Gate upsizing for tighter timing |
| **Inferred Latches / Macros** | `0` Latches / `0` Macros | **`0` Latches / `0` Macros** | Hold WNS = `0.00 ns` (Clean) |
| **VC SpyGlass Lint** | `0` Errors | **`0` Errors** | Tri-state output waived per spec |

## Repository Structure
* `rtl/` — Synthesizable Verilog modules (`router_fifo.v`, `router_sync.v`, `router_register.v`, `router_fsm.v`, `router_top.v`)
* `tb/` — Self-checking scoreboard testbenches (`router_fifo_tb.v`, `router_sync_tb.v`, `router_register_tb.v`, `router_fsm_tb.v`, `router_top_tb.v`)
* `scripts/` — VC SpyGlass lint (`vc_lint.tcl`), SDC constraints (`router_top.sdc`), and Design Compiler scripts (`synth_top_v1.tcl`, `synth_top_v2.tcl`)
* `reports/` — Lint summary and v1/v2 synthesis area, timing, power, and QoR reports
