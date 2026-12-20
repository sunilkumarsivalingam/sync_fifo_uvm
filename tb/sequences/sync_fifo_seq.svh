class sync_fifo_reset_seq extends uvm_sequence #(sync_fifo_seq_item);

    `uvm_object_utils(sync_fifo_reset_seq)

    function new(string name="sync_fifo_reset_seq");
        super.new(name);
    endfunction

    virtual task body();
        sync_fifo_seq_item trn;
        trn = sync_fifo_seq_item::type_id::create("reset item");
        start_item(trn);
        //Sending a Reset Transaction - If randomize() solver returns 1 - SUCCESS and 0 - FAILURE
        if (!trn.randomize() with {
            trn.reset == 1'b1;
            trn.wr_en == 1'b0;
            trn.rd_en == 1'b0;
            trn.data_in == '0;
        }) begin
            `uvm_fatal("RESET SEQ", "Reset Item Randomization Failed.");
        end
        end_item(trn);
    endtask

endclass