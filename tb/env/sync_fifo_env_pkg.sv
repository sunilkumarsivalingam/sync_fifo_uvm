package sync_fifo_env_pkg;

    timeunit 1ns;
    timeprecision 1ps;

    import uvm_pkg::*;
    import sync_fifo_pkg::*;
    import sync_fifo_agent_pkg::*;

    `include "uvm_macros.svh"
    `include "sync_fifo_predictor.svh"
    `include "sync_fifo_scoreboard.svh"
    `include "sync_fifo_coverage.svh"
    `include "sync_fifo_env.svh"

endpackage