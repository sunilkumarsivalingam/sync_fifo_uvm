class sync_fifo_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(sync_fifo_scoreboard)

    //TLM fifo
    uvm_tlm_analysis_fifo #(sync_fifo_seq_item) actual_fifo;
    uvm_tlm_analysis_fifo #(sync_fifo_seq_item) expected_fifo;

    function new(string name, uvm_component parent);
        super.new(name, parent);

        actual_fifo = new("actual_fifo", this);
        expected_fifo = new("expected_fifo", this);
    endfunction

    task run_phase(uvm_phase phase);

        sync_fifo_seq_item actual_trn;
        sync_fifo_seq_item expected_trn;

        forever begin
            actual_fifo.get(actual_trn);
            expected_fifo.get(expected_trn);

            if((expected_trn.data_out === actual_trn.data_out) &&
                    (expected_trn.full === actual_trn.full) &&
                        (expected_trn.empty === actual_trn.empty)) begin
                `uvm_info("Scoreboard","PASS", UVM_LOW);
            end
            else begin
                `uvm_error("Scoreboard","Transaction Missmatch");
                print_comparison(actual_trn, expected_trn);
            end
        end

    endtask

    function void print_comparison(sync_fifo_seq_item actual_trn, sync_fifo_seq_item expected_trn);
        $display("+------------------+------------+------------+");
        $display("| Transaction Item | Expected   | Actual     |");
        $display("+------------------+------------+------------+");
        $display("| reset            |    %-1b       |    %b       |", expected_trn.reset, actual_trn.reset);
        $display("| wr_en            |    %-1b       |    %b       |", expected_trn.wr_en, actual_trn.wr_en);
        $display("| rd_en            |    %-1b       |    %b       |", expected_trn.rd_en, actual_trn.rd_en);
        $display("| data_in          |    %d     |    %d     |", expected_trn.data_in, actual_trn.data_in);
        $display("| data_out         |   %d      |   %d      |", expected_trn.data_out, actual_trn.data_out);
        $display("| full             |    %-1b       |    %b       |", expected_trn.full, actual_trn.full);
        $display("| empty            |    %-1b       |    %b       |", expected_trn.empty, actual_trn.empty);
        $display("+------------------+------------+------------+");
    endfunction

endclass