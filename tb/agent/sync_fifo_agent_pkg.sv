package sync_fifo_agent_pkg;

    timeunit 1ns;
    timeprecision 1ps;
        
    import uvm_pkg::*;
    import sync_fifo_pkg::*;

    `include "uvm_macros.svh"
    `include "sync_fifo_seq_item.svh"
    `include "sync_fifo_sequencer.svh"
    `include "sync_fifo_driver.svh"
    `include "sync_fifo_monitor.svh"
    `include "sync_fifo_agent.svh"

endpackage