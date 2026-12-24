module sync_fifo_tb;

    timeunit 1ns;
    timeprecision 1ps;

    import uvm_pkg::*;
    import sync_fifo_pkg::*;
    import sync_fifo_test_pkg::*;

    sync_fifo_intf fifo_intf();

    sync_fifo_assertions sync_fifo_assertions_i (
        .fifo_intf(fifo_intf)
    );

    sync_fifo sync_fifo_DUT(
        .fifo_intf(fifo_intf)
    );

    //sync_fifo_intf.TB fifo_vif;

    /* Clock Generation - 100 Mhz */
    initial begin
        fifo_intf.clk = 1'b0;
        forever #5 fifo_intf.clk = ~fifo_intf.clk;
    end

    initial begin
        uvm_config_db #(virtual sync_fifo_intf.TB)::set(null, "*", "vif", fifo_intf);
        run_test();
    end

endmodule