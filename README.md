# Synchronous FIFO verification with UVM

This project verifies a parameterized SystemVerilog FIFO using a black-box UVM testbench. The reference model predicts FIFO behavior from the inputs sampled at the interface. The scoreboard compares the predicted and observed values of `data_out`, `full`, and `empty`.

## FIFO behavior

- The testbench generates a 100 MHz clock with a 10 ns period.
- Active-high synchronous reset clears the FIFO and sets the registered read output to zero.
- A successful read returns the oldest stored word. The output holds its previous value whenever no read is accepted.
- Read and write acceptance use the FIFO state before the rising edge. When both enables are high, an empty FIFO accepts only the write, a full FIFO accepts only the read, and a partially occupied FIFO accepts both.

## Verification test plan

**2 completed · 9 partially covered · 7 pending** across 18 planned checks. Completed means the named test ran successfully. Partial means random traffic exercised the behavior and the dedicated test remains open. Pending means the planned scenario still needs implementation or verification.

| ID | Test | Status | Stimulus and expected behavior |
| --- | --- | --- | --- |
| TC01 | Initial reset | Completed | `sync_fifo_reset_test` checked that reset clears `full`, asserts `empty` and zeros `data_out`. |
| TC02 | Reset during traffic | Pending | Reset a nonempty FIFO with requests active. Verify reset takes priority and no old words reappear. |
| TC03 | Basic write and read | Partial | Write one known word to an empty FIFO, read it back and check the return to empty. |
| TC04 | FIFO ordering | Partial | Write distinct and repeated words, then check every read for loss, duplication and reordering. |
| TC05 | Fill FIFO | Partial | Issue `DEPTH` writes from empty. Check that only the last accepted write asserts `full`. |
| TC06 | Drain FIFO | Partial | Read all words from a full FIFO. Check that only the last accepted read asserts `empty`. |
| TC07 | Overflow and recovery | Partial | Fill the FIFO, attempt three extra writes, read once, write a new word and drain. Verify rejected writes caused no corruption. |
| TC08 | Underflow and recovery | Partial | Attempt repeated reads while empty. Check output stability, then write and read a known word. |
| TC09 | Simultaneous requests while empty | Partial | Accept only the write, hold the output and verify the written word on the next read. |
| TC10 | Simultaneous requests while full | Partial | Accept only the read. Verify the oldest word, deassertion of `full` and rejection of the new word. |
| TC11 | Simultaneous requests at partial occupancy | Partial | Test at occupancy 1 and `DEPTH-1`. Accept both operations, preserve occupancy and check ordering. |
| TC12 | Data patterns | Pending | Write and read all zeros, all ones, alternating bits and repeated values. Check each returned word. |
| TC13 | Pointer wraparound | Pending | Repeat fill and drain cycles across several FIFO lengths. Check ordering and flags through each wrap. |
| TC14 | Back-to-back traffic | Pending | Remove the driver's idle gap for this test. Issue requests on consecutive clocks and check every transfer. |
| TC15 | Constrained-random read/write | Completed | `sync_fifo_read_write_test` passed all 21 comparisons with reset plus 20 random items. A 200-item run extended coverage. |
| TC16 | Random stress | Pending | Run at least 2,000 random items, drain remaining words and check for unmatched transactions. |
| TC17 | Multi-seed regression | Pending | Run multiple seeds in separate directories. Record outcomes and retain failing seeds for replay. |
| TC18 | Parameter sweep | Pending | Repeat boundary and ordering tests across supported depths and widths, rebuilding for each configuration. |

**Next task — TC12.** After reset, write an all-ones word with reads disabled. Then issue a read-only request and verify the scoreboard result and the `data_out_max` bin.

## Run a simulation

The simulation scripts use Cadence Xcelium (`xrun`) and Integrated Metrics Center (`imc`). The recorded runs used Xcelium 25.03-s013 with Cadence UVM 1.1d.

Start at the repository root. The file lists use relative paths, so run simulations from a directory exactly one level below `sim/work/`.

```bash
chmod +x sim/scripts/run.sh sim/scripts/generate_report.sh
mkdir -p sim/work/read_write_200
cd sim/work/read_write_200

../../scripts/run.sh +UVM_TESTNAME=sync_fifo_read_write_test +NUM_TRANSACTIONS=200 -svseed 1
../../scripts/generate_report.sh
```

| Test | Stimulus | Expected scoreboard comparisons |
| --- | --- | ---: |
| `sync_fifo_reset_test` | One synchronous reset | 1 |
| `sync_fifo_read_write_test` | Reset followed by N constrained-random transactions | N + 1 |

`+NUM_TRANSACTIONS` defaults to 20 random transactions. The example requests 200 in one simulation, for 201 comparisons including reset. Use the same seed to reproduce a run. Use a separate directory for each test and seed because rerunning in the same directory overwrites coverage.

To run the reset test separately, start again at the repository root.

```bash
mkdir -p sim/work/reset
cd sim/work/reset
../../scripts/run.sh +UVM_TESTNAME=sync_fifo_reset_test
```

## Check the results

| Output in the run directory | What to inspect |
| --- | --- |
| `xrun.log` | Selected test and seed, scoreboard comparisons, assertion summary and UVM report |
| `cov_work/sync_fifo/uvm_run/` | Coverage database consumed by IMC |
| `reports/coverage_summary.txt` | Enabled metrics by instance |
| `reports/coverage_detailed.txt` | Code coverage, individual assertion results, coverpoints, bins and crosses |

Check for the expected number of scoreboard passes, zero UVM errors and fatals, and zero assertion failures. A mismatch prints an expected-versus-actual table. Check the assertion detail report separately to see which scenarios were exercised.

## Verification architecture

The test starts sequences on one active FIFO agent. The sequencer arbitrates requests and the driver applies each item on a falling edge. The driver inserts one idle cycle between transactions.

The monitor samples inputs on the rising edge when the testbench signal `txn_valid` is asserted. It samples outputs after the DUT updates and broadcasts the observed transaction through one analysis port.

| Connection | Purpose |
| --- | --- |
| Monitor to predictor | Update an independent reference queue and generate a fresh expected transaction |
| Monitor to scoreboard | Queue observed transactions in the actual analysis FIFO |
| Predictor to scoreboard | Queue predictions in the expected analysis FIFO for in-order comparison |
| Monitor to coverage subscriber | Sample control signals, flags, data ranges and the read/write cross |

The assertion module checks the interface on rising clock edges, including idle cycles skipped by the monitor. Its 13 properties cover reset and the four read/write combinations in each of the empty, partially occupied and full states.

## Coverage checkpoint

These results are from the read/write test. Each run includes one reset in addition to the random transactions shown.

| Metric | 20 random transactions | 200 random transactions |
| --- | ---: | ---: |
| DUT blocks covered | 10/10 | 10/10 |
| DUT expressions fully covered | 5/6 | 6/6 |
| DUT signal bits with toggle coverage | 6/6 | 6/6 |
| Interface signal bits with toggle coverage | 22/23 | 23/23 |
| FIFO assertions covered | 8/13 | 13/13 |
| Functional bins covered | 17/20 | 19/20 |
| IMC covergroup score | 85.42% | 95.83% |

The 200-transaction run recorded zero assertion failures. The covergroup score averages the coverpoint and cross scores. The raw bin ratio was 19/20 (95%).

**Open coverage item.** The monitor sampled the maximum input value once, but `data_out_max` remained uncovered. The input coverpoint alone cannot establish that the FIFO accepted the write. A planned directed test will reset the FIFO, write an all-ones word (`'1`), then read it back and check the result.

## Repository layout

| Directory | Contents |
| --- | --- |
| `rtl/` | FIFO parameters, interface and RTL |
| `tb/agent/` | Sequence item, sequencer, driver, monitor and agent |
| `tb/sequences/` | Reset and randomized traffic sequences |
| `tb/env/` | Predictor, scoreboard, coverage subscriber and environment |
| `tb/assertions/` | Interface-level SystemVerilog assertions |
| `tb/tests/` | Base, reset and read/write tests |
| `tb/top/` | Clock, DUT, interface, assertions, virtual interface configuration and UVM startup |
| `sim/filelist/` | RTL and testbench compilation lists |
| `sim/scripts/` | Xcelium simulation and IMC reporting scripts |
| `sim/work/` | Generated run directories and logs, kept out of Git |
