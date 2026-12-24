module sync_fifo_assertions(
    sync_fifo_intf fifo_intf
);

    import uvm_pkg::*;
    import sync_fifo_pkg::*;
    `include "uvm_macros.svh"

    int unsigned assertion_fail_count = 0;

    // Optional default sampling clock.
    // When enabled, properties using this clock may omit @(posedge fifo_intf.clk).
    /*
    default clocking cb;
        @(posedge fifo_intf.clk);
    endclocking
    */

// Reset Condition
    //Reset Behaviour
    property p_reset;
        @(posedge fifo_intf.clk)
            fifo_intf.reset |=> (!fifo_intf.full && fifo_intf.empty && (fifo_intf.data_out == '0));
    endproperty

// Full Condition
    // Idle
    property p_full_idle;
        @(posedge fifo_intf.clk) disable iff(fifo_intf.reset)
            (fifo_intf.full && !fifo_intf.wr_en && !fifo_intf.rd_en) |=> (fifo_intf.full && !fifo_intf.empty && $stable(fifo_intf.data_out));
    endproperty

    // Attempt Write
    property p_full_wr;
        @(posedge fifo_intf.clk) disable iff(fifo_intf.reset)
            (fifo_intf.full && fifo_intf.wr_en && !fifo_intf.rd_en) |=> (fifo_intf.full && !fifo_intf.empty && $stable(fifo_intf.data_out));
    endproperty

    // Attempt Read
    property p_full_rd;
        @(posedge fifo_intf.clk) disable iff(fifo_intf.reset)
            (fifo_intf.full && !fifo_intf.wr_en && fifo_intf.rd_en) |=> (!fifo_intf.full && !fifo_intf.empty && !$isunknown(fifo_intf.data_out));
    endproperty    

    // Simultaneous Read & Write
    property p_full_simultaneous;
        @(posedge fifo_intf.clk) disable iff(fifo_intf.reset)
            (fifo_intf.full && fifo_intf.wr_en && fifo_intf.rd_en) |=> (!fifo_intf.full && !fifo_intf.empty && !$isunknown(fifo_intf.data_out));
    endproperty 

//Empty Conditions
    // Idle
    property p_empty_idle;
        @(posedge fifo_intf.clk) disable iff(fifo_intf.reset)
            (fifo_intf.empty && !fifo_intf.wr_en && !fifo_intf.rd_en) |=> (fifo_intf.empty && !fifo_intf.full && $stable(fifo_intf.data_out));
    endproperty

    // Attempt Write
    property p_empty_wr;
        @(posedge fifo_intf.clk) disable iff(fifo_intf.reset)
            (fifo_intf.empty && fifo_intf.wr_en && !fifo_intf.rd_en) |=> (!fifo_intf.empty && !fifo_intf.full && $stable(fifo_intf.data_out));
    endproperty

    // Attempt Read
    property p_empty_rd;
        @(posedge fifo_intf.clk) disable iff(fifo_intf.reset)
            (fifo_intf.empty && !fifo_intf.wr_en && fifo_intf.rd_en) |=> (fifo_intf.empty && !fifo_intf.full && $stable(fifo_intf.data_out));
    endproperty

    // Simultaneous Read & Write
    property p_empty_simultaneous;
        @(posedge fifo_intf.clk) disable iff(fifo_intf.reset)
            (fifo_intf.empty && fifo_intf.wr_en && fifo_intf.rd_en) |=> (!fifo_intf.empty && !fifo_intf.full && $stable(fifo_intf.data_out));
    endproperty

// Partially Occupied
    // Idle
    property p_par_occ;
        @(posedge fifo_intf.clk) disable iff(fifo_intf.reset)
            (!fifo_intf.full && !fifo_intf.empty && !fifo_intf.wr_en && !fifo_intf.rd_en) |=> (!fifo_intf.full && !fifo_intf.empty && $stable(fifo_intf.data_out));
    endproperty

    // Attempt Write
    property p_par_occ_wr;
        @(posedge fifo_intf.clk) disable iff(fifo_intf.reset)
            (!fifo_intf.full && !fifo_intf.empty && fifo_intf.wr_en && !fifo_intf.rd_en) |=> (!fifo_intf.empty && $stable(fifo_intf.data_out));
            //Intentionally FULL is omitted in the output part as it creates ambiguity. Once bind and internal logic is integrated, it can be tested accurately.
    endproperty

    // Attempt Read
    property p_par_occ_rd;
        @(posedge fifo_intf.clk) disable iff(fifo_intf.reset)
            (!fifo_intf.full && !fifo_intf.empty && !fifo_intf.wr_en && fifo_intf.rd_en) |=> (!fifo_intf.full && !$isunknown(fifo_intf.data_out));
            //Intentionally EMPTY is omitted in the output part as it creates ambiguity. Once bind and internal logic is integrated, it can be tested accurately.
    endproperty

    // Simultaneous Read & Write
    property p_par_occ_simultaneous;
        @(posedge fifo_intf.clk) disable iff(fifo_intf.reset)
            (!fifo_intf.full && !fifo_intf.empty && fifo_intf.wr_en && fifo_intf.rd_en) |=> (!fifo_intf.empty && !fifo_intf.full && !$isunknown(fifo_intf.data_out));
    endproperty

//Assertions
//==================================================
// Reset Assertions
//==================================================

    a_reset:
        assert property(p_reset)
        else display_report("p_reset");


//==================================================
// Full FIFO Assertions
//==================================================

    a_full_idle:
        assert property(p_full_idle)
        else display_report("p_full_idle");

    a_full_wr:
        assert property(p_full_wr)
        else display_report("p_full_wr");

    a_full_rd:
        assert property(p_full_rd)
        else display_report("p_full_rd");

    a_full_simultaneous:
        assert property(p_full_simultaneous)
        else display_report("p_full_simultaneous");


//==================================================
// Empty FIFO Assertions
//==================================================

    a_empty_idle:
        assert property(p_empty_idle)
        else display_report("p_empty_idle");

    a_empty_wr:
        assert property(p_empty_wr)
        else display_report("p_empty_wr");

    a_empty_rd:
        assert property(p_empty_rd)
        else display_report("p_empty_rd");

    a_empty_simultaneous:
        assert property(p_empty_simultaneous)
        else display_report("p_empty_simultaneous");


//==================================================
// Partially Occupied FIFO Assertions
//==================================================

    a_par_occ:
        assert property(p_par_occ)
        else display_report("p_par_occ");

    a_par_occ_wr:
        assert property(p_par_occ_wr)
        else display_report("p_par_occ_wr");

    a_par_occ_rd:
        assert property(p_par_occ_rd)
        else display_report("p_par_occ_rd");

    a_par_occ_simultaneous:
        assert property(p_par_occ_simultaneous)
        else display_report("p_par_occ_simultaneous");


    // Helper FUnction to display error
    function automatic void display_report(input string p_name);

        assertion_fail_count++;

        `uvm_error("ASSERTIONS",
            $sformatf("%s failed | full=%0b empty=%0b data_out=0x%0h",
                    p_name,
                    $sampled(fifo_intf.full),
                    $sampled(fifo_intf.empty),
                    $sampled(fifo_intf.data_out)))
    endfunction


    // To dislay the summary of Assertions
    final begin
        $display("======================================");

        if (assertion_fail_count == 0)
            $display("ASSERTION SUMMARY: PASS");
        else
            $display("ASSERTION SUMMARY: FAIL - %0d failures", assertion_fail_count);

        $display("======================================");
    end
endmodule
