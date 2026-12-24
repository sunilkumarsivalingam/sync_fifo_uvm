# Synchronous FIFO verification with UVM

This project verifies a parameterized SystemVerilog FIFO using a black-box UVM testbench. The reference model predicts FIFO behavior from the inputs sampled at the interface. The scoreboard compares the predicted and observed values of `data_out`, `full`, and `empty`.

## FIFO behavior

- The testbench generates a 100 MHz clock with a 10 ns period.
- Active-high synchronous reset clears the FIFO and sets the registered read output to zero.
- A successful read returns the oldest stored word. The output holds its previous value whenever no read is accepted.
- Read and write acceptance use the FIFO state before the rising edge. When both enables are high, an empty FIFO accepts only the write, a full FIFO accepts only the read, and a partially occupied FIFO accepts both.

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
