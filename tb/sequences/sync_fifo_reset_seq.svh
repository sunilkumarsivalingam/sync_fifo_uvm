class sync_fifo_reset_seq extends uvm_sequence #(sync_fifo_seq_item);

    `uvm_object_utils(sync_fifo_reset_seq)

    function new(string name="sync_fifo_reset_seq");
        super.new(name);
    endfunction

    virtual task body();
        // Declare a sequence item handle (initially null)
        sync_fifo_seq_item trn;

        // Create a sequence item object using the UVM factory
        // and assign its handle to trn
        trn = sync_fifo_seq_item::type_id::create("reset item");

        // Request permission from the sequencer to send the transaction
        // Blocks until the sequencer grants permission in response to
        // the driver's seq_item_port.get_next_item(req) request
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

        // Send the randomized sequence to sequencer
        // and wait untill the driver acknowledges completion using item_done()
        finish_item(trn);
    endtask

endclass