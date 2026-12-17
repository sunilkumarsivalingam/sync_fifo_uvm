# Synchronous FIFO Verification with UVM

This project builds a UVM testbench from scratch for a parameterized synchronous FIFO previously verified with a pure SystemVerilog testbench. The goal is to verify the same FIFO specification using a reusable UVM agent, an independent reference model, a scoreboard, interface assertions, and functional coverage.

**Current status:** RTL baseline. The UVM testbench and simulation scripts are planned for subsequent commits.

## FIFO behavior

- The FIFO uses one clock for reads and writes. Reset is active high and synchronous.
- `DATA_WIDTH` sets the word width. `DEPTH` sets the number of entries. The current pointer scheme supports power-of-two depths of two or greater.
- A write is accepted on a rising edge when `wr_en` is high and the FIFO starts that edge with space available.
- A read is accepted on a rising edge when `rd_en` is high and the FIFO starts that edge with data available. An accepted read updates the registered `data_out` with the oldest stored word.
- Reset takes priority over both requests. It makes the FIFO empty and clears `data_out`. Between accepted reads, `data_out` holds its value unless reset is asserted.

When both enables are high, the FIFO state **before the rising edge** determines which requests are accepted.

| Starting state | Write accepted | Read accepted | Result |
|---|---|---|---|
| Empty | Yes | No | The new word is stored. `data_out` holds its value. |
| Partially occupied | Yes | Yes | The oldest word is returned, the new word is stored, and occupancy stays the same. |
| Full | No | Yes | The oldest word is returned, the write is ignored, and one entry becomes available. |

## RTL source files

| File | Purpose |
|---|---|
| `rtl/sync_fifo_pkg.sv` | Defines data width, FIFO depth, and derived address and pointer widths. |
| `rtl/sync_fifo_intf.sv` | Declares the FIFO signals and DUT/testbench modports. |
| `rtl/sync_fifo_top.sv` | Implements the `sync_fifo` module, including storage, read/write pointers, and status flags. |

Compile the RTL in the order shown above.

## Planned UVM verification

The testbench will use **black-box verification**. The monitor will observe the FIFO interface. A predictor will use the sampled requests and its own reference queue to calculate expected results independently of the DUT’s internal pointers and memory.

| Directory | Planned contents |
|---|---|
| `tb/agent/` | Sequence item, sequencer, driver, monitor, and FIFO agent |
| `tb/sequences/` | Reset, directed boundary, and constrained-random stimulus |
| `tb/env/` | Predictor, scoreboard, functional coverage subscriber, and environment |
| `tb/tests/` | Base test and scenario-specific UVM tests |
| `tb/assertions/` | SystemVerilog assertions reused from the pure-SV project to check interface behavior |
| `tb/top/` | HDL top that generates the clock, instantiates the interface, DUT, and assertions, and starts UVM |
| `sim/filelists/` | RTL and testbench compilation file lists |
| `sim/scripts/` | Cadence Xcelium simulation, regression, and IMC reporting scripts |
| `sim/work/` | Local run outputs organized by test and seed, excluded from Git |

## Verification goals

1. Check reset at startup and during traffic.
2. Verify FIFO ordering across fill, drain, and pointer wraparound.
3. Verify that a write while full preserves queued data and a read while empty preserves `data_out`.
4. Exercise idle, read-only, write-only, and simultaneous requests in empty, partially occupied, and full states.
5. Run constrained-random traffic across multiple seeds and supported depths.
6. Track scoreboard results, assertion failures, and functional coverage for each run.